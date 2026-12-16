#!/usr/bin/env python3
"""Run a single audit worker under CPU, wall-clock and memory limits."""

import argparse
import ctypes
import errno
import os
import resource
import signal
import subprocess
import sys
import tempfile
import time


MIB = 1 << 20


def rss_reader(linux):
    if linux:
        page_size = os.sysconf("SC_PAGE_SIZE")

        def read(pid):
            try:
                with open(f"/proc/{pid}/statm", encoding="ascii") as statm:
                    return int(statm.read().split()[1]) * page_size
            except FileNotFoundError:
                return 0  # The worker exited before the sample.

        return read

    if sys.platform != "darwin":
        raise OSError(f"RSS monitoring is unsupported on {sys.platform}")

    # The Darwin SDK declares PROC_PIDTASKINFO=4. Its proc_taskinfo contains
    # six uint64_t values followed by twelve int32_t values. RSS is the
    # second uint64_t value in bytes.
    libproc = ctypes.CDLL("/usr/lib/libproc.dylib", use_errno=True)
    proc_pidinfo = libproc.proc_pidinfo
    proc_pidinfo.argtypes = (ctypes.c_int, ctypes.c_int, ctypes.c_uint64, ctypes.c_void_p, ctypes.c_int)
    proc_pidinfo.restype = ctypes.c_int
    taskinfo = (ctypes.c_uint64 * 12)()
    size = ctypes.sizeof(taskinfo)

    def read(pid):
        ctypes.set_errno(0)
        copied = proc_pidinfo(pid, 4, 0, ctypes.byref(taskinfo), size)
        if copied == size:
            return taskinfo[1]
        code = ctypes.get_errno()
        if not copied and code in (0, errno.ESRCH):
            return 0  # wait4 supplies the peak RSS for an exited worker.
        raise OSError(code, f"proc_pidinfo returned {copied} bytes, expected {size}")

    return read


def copy_output(source, target):
    source.seek(0)
    while True:
        block = source.read(65536)
        if not block:
            break
        target.write(block)
    target.flush()


def run(args):
    memory_limit = args.memory_mib * MIB
    linux = sys.platform.startswith("linux")

    def set_limits():
        resource.setrlimit(resource.RLIMIT_CPU, (args.cpu_seconds, args.cpu_seconds + 1))
        if linux:
            resource.setrlimit(resource.RLIMIT_AS, (memory_limit, memory_limit))

    start = time.monotonic()
    peak = 0
    reason = None
    with tempfile.TemporaryFile() as out, tempfile.TemporaryFile() as err:
        try:
            sample_rss = rss_reader(linux)
            child = subprocess.Popen(
                args.command,
                stdin=subprocess.DEVNULL,
                stdout=out,
                stderr=err,
                start_new_session=True,
                preexec_fn=set_limits,
            )
        except (OSError, subprocess.SubprocessError) as exc:
            print(f"INCOMPLETE worker setup failed ({exc})")
            return 2

        waited = 0
        try:
            while True:
                waited, status, usage = os.wait4(child.pid, os.WNOHANG)
                if waited:
                    break
                remaining = args.wall_seconds - (time.monotonic() - start)
                if remaining <= 0:
                    reason = "wall-clock limit"
                    break
                peak = max(peak, sample_rss(child.pid))
                if peak > memory_limit:
                    reason = "RSS limit"
                    break
                time.sleep(min(remaining, 0.05))
        except (KeyboardInterrupt, OSError, RuntimeError, ValueError) as exc:
            reason = f"monitor interrupted or failed ({type(exc).__name__}: {exc})"
        finally:
            if not waited:
                try:
                    os.killpg(child.pid, signal.SIGKILL)
                except ProcessLookupError:
                    pass
                _, status, usage = os.wait4(child.pid, 0)
            child.returncode = os.waitstatus_to_exitcode(status)

        elapsed = time.monotonic() - start
        cpu = usage.ru_utime + usage.ru_stime
        rss_unit = 1 if sys.platform == "darwin" else 1024
        peak = max(peak, usage.ru_maxrss * rss_unit)
        if reason is None:
            if elapsed > args.wall_seconds:
                reason = "wall-clock limit"
            elif cpu >= args.cpu_seconds or child.returncode == -signal.SIGXCPU:
                reason = "CPU limit"
            elif peak > memory_limit:
                reason = "peak RSS limit"
            elif child.returncode == -signal.SIGKILL:
                reason = "worker killed"
            elif child.returncode:
                err.seek(max(0, err.seek(0, os.SEEK_END) - 16384))
                if b"MemoryError" in err.read():
                    reason = "worker memory allocation failed"

        stats = (
            f"worker_exit={child.returncode} wall_seconds={elapsed:.3f}/{args.wall_seconds} "
            f"cpu_seconds={cpu:.3f}/{args.cpu_seconds} rss_mib={peak / MIB:.2f}/{args.memory_mib} "
            f"memory_guard={'RLIMIT_AS+RSS' if linux else 'sampled_RSS+peak_rusage'}"
        )
        copy_output(err, sys.stderr.buffer)
        if reason:
            print(f"INCOMPLETE {reason} {stats}")
            return 2
        copy_output(out, sys.stdout.buffer)
        if child.returncode:
            print(f"FAIL {stats}")
            return 1
        print(f"GUARD PASS {stats}")
        return 0


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--wall-seconds", type=float, default=45)
    parser.add_argument("--cpu-seconds", type=int, default=30)
    parser.add_argument("--memory-mib", type=int, default=512)
    parser.add_argument("command", nargs=argparse.REMAINDER)
    args = parser.parse_args()
    if args.command[:1] == ["--"]:
        args.command = args.command[1:]
    if not args.command or min(args.wall_seconds, args.cpu_seconds, args.memory_mib) <= 0:
        parser.error("a command and positive resource limits are required")
    return run(args)


if __name__ == "__main__":
    sys.exit(main())
