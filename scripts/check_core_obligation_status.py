#!/usr/bin/env python3
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1]
import sys
sys.path.insert(0, str(ROOT / "tools"))
from lean_obligation_scan import strip_noncode
STATUS_DOC = ROOT / "docs/status/OPEN_OBLIGATION_INVENTORY_2026_04_27.md"
FORMAL_DOC = ROOT / "docs/status/FORMAL_STATUS_2026_04_27.md"
README = ROOT / "README.md"

PATTERNS = {
    "axiom": re.compile(r"^\s*axiom\s+"),
    "admit": re.compile(r"\badmit\b"),
    "sorry": re.compile(r"\bsorry\b"),
}

def lean_files():
    return [
        p for p in ROOT.rglob("*.lean")
        if ".lake" not in p.parts and ".git" not in p.parts
    ]

def counts() -> dict[str, int]:
    out = {k: 0 for k in PATTERNS}
    for p in lean_files():
        for line in strip_noncode(p.read_text(encoding="utf-8")).splitlines():
            for name, rx in PATTERNS.items():
                if rx.search(line):
                    out[name] += 1
    return out

def main() -> int:
    if not STATUS_DOC.exists():
        print(f"missing status document: {STATUS_DOC.relative_to(ROOT)}")
        return 1

    if not FORMAL_DOC.exists():
        print(f"missing formal status document: {FORMAL_DOC.relative_to(ROOT)}")
        return 1

    if not README.exists():
        print("missing README.md")
        return 1

    text = STATUS_DOC.read_text(encoding="utf-8", errors="ignore")
    formal_text = FORMAL_DOC.read_text(encoding="utf-8", errors="ignore")
    readme_text = README.read_text(encoding="utf-8", errors="ignore")
    c = counts()

    required = [
        "Status: Axiomatic Core / Trusted-Base Prototype",
        "It currently contains axioms, admits, or sorries",
        "Axiom count: " + str(c["axiom"]),
        "Admit count: " + str(c["admit"]),
        "Sorry count: " + str(c["sorry"]),
    ]

    missing = [s for s in required if s not in text]
    if missing:
        print("core open-obligation status check failed")
        for s in missing:
            print(f"missing: {s}")
        return 1

    formal_required = [
        "Status: Axiomatic Core / Trusted-Base Prototype",
        "The repository builds, but build success is not theorem verification.",
        "`axiom` is a trusted assumption, not a proof.",
        "`admit` is a proof hole.",
        "If `axiom + admit + sorry > 0`, no theorem-closure claim is allowed.",
    ]
    formal_missing = [s for s in formal_required if s not in formal_text]
    if formal_missing:
        print("core formal-status boundary check failed")
        for s in formal_missing:
            print(f"missing: {s}")
        return 1

    # Check the current Formal Status section, not the dated prototype label.
    # Whitespace normalization permits Markdown line wrapping, not missing safeguards.
    section = re.search(r"(?ms)^## Formal Status\s*\n(.*?)(?=^## |\Z)", readme_text)
    if section is None:
        print("missing README Formal Status section")
        return 1
    readme_status = " ".join(section.group(1).split())
    readme_required = [
        "Status: Mixed portfolio of audited mathematical theorems, conditional research modules, infrastructure, and legacy axiomatic prototypes.",
        "A successful build means the checked target compiles; it does not establish that every declaration is free from unresolved assumptions or proof holes.",
        "A current repository-wide source and dependency audit remains OPEN; the historical inventory does not establish today's counts.",
        "LEAN_VERIFIED applies only to a stated theorem and audited dependencies.",
        "A project-defined `axiom` is an assumption, not a proof. Results relying on such axioms are conditional on those assumptions.",
        "`admit`, `sorry`, or `sorryAx` dependencies are unresolved proof holes, not evidence of a Lean-verified proof.",
        "Historical inventory: `docs/status/OPEN_OBLIGATION_INVENTORY_2026_04_27.md`.",
    ]
    readme_missing = [s for s in readme_required if s not in readme_status]
    if readme_missing:
        print("README formal-status block check failed")
        for s in readme_missing:
            print(f"missing: {s}")
        return 1

    print({
        "status": "PASS",
        "axiom_count": c["axiom"],
        "admit_count": c["admit"],
        "sorry_count": c["sorry"],
        "status_doc": str(STATUS_DOC.relative_to(ROOT)),
        "formal_status_doc": str(FORMAL_DOC.relative_to(ROOT)),
        "readme_status_block": "PASS",
    })
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
