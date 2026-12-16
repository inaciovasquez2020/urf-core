#!/usr/bin/env python3
"""Independent finite-field oracle and endpoint-selection DP replay."""

from argparse import ArgumentParser
from collections import Counter
from itertools import combinations

from homological_completion import (
    NiceNode, _Profile, _forget, _introduce, _join, _new_roles, _observe,
    _solve_pattern, solve,
)

PRIMES = (2, 3, 5)


def field_rank(rows, width, prime):
    """Forward elimination only, independent of the separator implementation."""
    pivot = 0
    for col in range(width):
        found = next((i for i in range(pivot, len(rows)) if rows[i][col] % prime), None)
        if found is None:
            continue
        rows[pivot], rows[found] = rows[found], rows[pivot]
        scale = pow(int(rows[pivot][col]), -1, prime)
        for i in range(pivot + 1, len(rows)):
            factor = rows[i][col] * scale % prime
            if factor:
                rows[i][col:] = [
                    (entry - factor * leading) % prime
                    for entry, leading in zip(rows[i][col:], rows[pivot][col:])
                ]
        pivot += 1
    return pivot


def betti_one(n, edges, prime):
    edge_order = tuple(sorted(edges))
    edge_index = {edge: i for i, edge in enumerate(edge_order)}
    incidence = [[0] * len(edge_order) for _ in range(n)]
    for i, (a, b) in enumerate(edge_order):
        incidence[a][i], incidence[b][i] = -1, 1
    boundaries = []
    for a, b, c in combinations(range(n), 3):
        ab, ac, bc = (a, b), (a, c), (b, c)
        if all(edge in edge_index for edge in (ab, ac, bc)):
            row = [0] * len(edge_order)
            row[edge_index[ab]] = row[edge_index[bc]] = 1
            row[edge_index[ac]] = -1
            boundaries.append(row)
    return (len(edge_order) - field_rank(incidence, len(edge_order), prime)
            - field_rank(boundaries, len(edge_order), prime))


def exhaustive(n, edges, budget, prime):
    """Return every successful subset and the number of subsets inspected."""
    available = tuple(edge for edge in combinations(range(n), 2) if edge not in edges)
    successes = set()
    inspected = 0
    for size in range(min(budget, len(available)) + 1):
        for additions in combinations(available, size):
            inspected += 1
            if betti_one(n, edges.union(additions), prime) == 0:
                successes.add(additions)
    return successes, inspected


def extend(nodes, at, bags):
    for bag in bags:
        nodes.append(NiceNode(tuple(sorted(bag)), (at,)))
        at = len(nodes) - 1
    return at


def split_decomposition(separator, *interiors):
    """One branch per listed interior, meeting at the common separator."""
    nodes = []
    roots = []
    for interior in interiors:
        nodes.append(NiceNode((), ()))
        middle = (*separator, *interior)
        at = extend(nodes, len(nodes) - 1, (middle[:i] for i in range(1, len(middle) + 1)))
        at = extend(nodes, at, (middle[:i] for i in range(len(middle) - 1, len(separator) - 1, -1)))
        roots.append(at)
    at = roots[0]
    for right in roots[1:]:
        nodes.append(NiceNode(tuple(separator), (at, right)))
        at = len(nodes) - 1
    extend(nodes, at, (separator[:i] for i in range(len(separator) - 1, -1, -1)))
    return nodes


def path_decomposition(n):
    return split_decomposition((), tuple(range(n)))


def frontier_decomposition(order, edges):
    neighbors = {v: set() for v in order}
    for a, b in edges:
        neighbors[a].add(b)
        neighbors[b].add(a)
    unseen = set(order)
    bag = set()
    nodes = [NiceNode((), ())]
    for v in order:
        unseen.remove(v)
        bag.add(v)
        extend(nodes, len(nodes) - 1, [bag])
        for forgotten in sorted(u for u in bag if not neighbors[u] & unseen):
            bag.remove(forgotten)
            extend(nodes, len(nodes) - 1, [bag])
    return nodes


def cycle(start, size):
    return frozenset(
        tuple(sorted((start + i, start + ((i + 1) % size)))) for i in range(size)
    )


def named_cases():
    c4 = cycle(0, 4)
    c5 = cycle(0, 5)
    hubs = frozenset((hub, leaf) for hub in (0, 1) for leaf in (2, 3, 4))
    return (
        ("empty", 0, frozenset(), 1, path_decomposition(0), {()}),
        ("triangle present", 3, cycle(0, 3), 1, path_decomposition(3), {()}),
        ("cycle survives zero budget", 4, c4, 0, split_decomposition((0, 2), (1,), (3,)), set()),
        ("one chord inserts two triangles across join", 4, c4, 1,
         split_decomposition((0, 2), (1,), (3,)), {((0, 2),), ((1, 3),)}),
        ("split endpoints and three common-neighbor triangles", 5, hubs, 1,
         split_decomposition((2, 3, 4), (0,), (1,)), {((0, 1),)}),
        ("one chord cannot fill pentagon", 5, c5, 1,
         split_decomposition((0, 2), (1,), (3, 4)), set()),
        ("pentagon requires shared endpoint of two chords", 5, c5, 2,
         split_decomposition((0, 2), (1,), (3, 4)),
         {((0, 2), (0, 3)), ((0, 2), (2, 4)), ((0, 3), (1, 3)),
          ((1, 3), (1, 4)), ((1, 4), (2, 4))}),
        ("empty join preserves separate obstructions", 8, c4 | cycle(4, 4), 1,
         split_decomposition((), (0, 1, 2, 3), (4, 5, 6, 7)), set()),
        ("empty join combines distinct augmentations", 8, c4 | cycle(4, 4), 2,
         split_decomposition((), (0, 1, 2, 3), (4, 5, 6, 7)),
         {(left, right) for left in ((0, 2), (1, 3)) for right in ((4, 6), (5, 7))}),
    )


def compare(name, n, edges, budget, prime, nodes, counts, expected=None):
    successes, inspected = exhaustive(n, edges, budget, prime)
    if expected is not None and successes != expected:
        raise AssertionError(f"{name}: F{prime} independent oracle gave {successes}, expected {expected}")
    answer = solve(n, edges, budget, prime, nodes)
    if answer is None:
        if successes:
            raise AssertionError(f"{name}: F{prime} false negative; feasible additions {sorted(successes)}")
    else:
        witness = tuple(sorted(answer))
        if witness not in successes:
            raise AssertionError(f"{name}: F{prime} invalid witness {answer}; feasible additions {sorted(successes)}")
    counts["queries"] += 1
    counts["oracle_augmentations"] += inspected
    counts["yes" if successes else "no"] += 1


def field_sensitive_case(prime):
    # Barycentric subdivision of the six-vertex triangulation of RP².
    facets = ("012", "013", "024", "035", "045", "125", "134", "145", "234", "235")
    faces = sorted({frozenset(face) for facet in facets for size in (1, 2, 3)
                    for face in combinations(facet, size)}, key=lambda f: (len(f), sorted(f)))
    edges = frozenset((i, j) for i, j in combinations(range(len(faces)), 2) if faces[i] < faces[j])
    observed = betti_one(len(faces), edges, prime)
    if observed != int(prime == 2):
        raise AssertionError(f"F{prime} oracle beta_1 of RP² was {observed}")
    order = (15, 19, 11, 2, 0, 26, 14, 5, 3, 17, 1, 30, 24, 4, 28, 29,
             21, 25, 10, 20, 8, 27, 9, 18, 23, 22, 13, 16, 12, 7, 6)
    expected = set() if prime == 2 else {()}
    return "RP² distinguishes coefficient fields", len(faces), edges, 0, frontier_decomposition(order, edges), expected


def transition_checks(prime):
    checks = 0

    def check(name, actual, expected):
        nonlocal checks
        if actual != expected:
            raise AssertionError(f"{name}: F{prime} got {actual!r}, expected {expected!r}")
        checks += 1

    def introduce_all(neighbors):
        profile, h = _Profile(), 0
        for vertex, adjacent in enumerate(neighbors):
            profile, h = _introduce(profile, h, vertex, adjacent, prime)
        return profile, h

    triangle, h = introduce_all(((), (0,), (0, 1)))
    check("signed triangle insertion", (triangle.relations, h), (((1, prime - 1, 1),), 0))
    check("join with a shared triangle", _join(triangle, h, triangle, h, prime), (triangle, 0))

    cone, h = introduce_all(((), (0,), (1,), (0, 2), (0, 1, 2, 3)))
    boundary = _forget(cone, 4, prime)
    check("forget center of square cone", (boundary, h), (
        _Profile((0, 1, 2, 3), ((0, 1), (0, 3), (1, 2), (2, 3)),
                 ((0, 1, 2, 3),), ((1, prime - 1, 1, 1),)), 0
    ))
    check("forget boundary coordinate before projection", _forget(boundary, 0, prime), (
        _Profile((1, 2, 3), ((1, 2), (2, 3)), ((1, 2, 3),), ())
    ))

    split, h = introduce_all(((), ()))
    left, h_left = _introduce(split, h, 2, (0, 1), prime)
    right, h_right = _introduce(split, h, 3, (0, 1), prime)
    linked = _Profile((0, 1), (), ((0, 1),), ())
    check("join two paths with empty boundary edge set", _join(
        _forget(left, 2, prime), h_left, _forget(right, 3, prime), h_right, prime
    ), (linked, 1))

    check("already selected endpoint label is unavailable", set(_new_roles((3, 4), (0, -1))),
          {(-1, 0), (-1, 1), (-1, 2), (-1, 3), (4, 0)})
    selected_and_ordinary = ((3, 0, 0), (-1, 1, 0))
    two_selected = ((3, 0, 0), (4, 0, 0))
    edge = {(0, 1)}
    check("observe positive ordinary-label adjacency",
          _observe(selected_and_ordinary, (0, 1), edge, 3, {}, 0),
          (((3, 0, 0), (-1, 1, 1)), 0))
    check("reject positive ordinary-label guess contradicted in bag",
          _observe(selected_and_ordinary, (0, 1), set(), 3, {}, 0), None)
    check("reject negative ordinary-label guess contradicted in bag",
          _observe(((3, 0, 0), (-1, 0, 0)), (0, 1), edge, 3, {}, 0), None)
    check("observe positive label-label adjacency",
          _observe(two_selected, (0, 1), edge, 3, {(3, 4): 1}, 0), (two_selected, 1))
    check("reject original adjacency on an augmenting label pair",
          _observe(two_selected, (0, 1), edge, 3, {}, 0), None)
    additions = ((3, 4), (3, 5))
    old = ((4, 5),)
    check("reject positive label-label guess with no witness in any bag", _solve_pattern(
        3, set(), prime, split_decomposition((), (0,), (1,), (2,)),
        (3, 4, 5), set(additions + old), (additions, old)
    ), None)
    return checks


def run(smoke):
    for prime in PRIMES:
        counts = Counter()
        checks = transition_checks(prime)
        print(f"F{prime} transition_checks={checks} PASS", flush=True)
        for name, n, edges, budget, nodes, expected in named_cases():
            compare(name, n, edges, budget, prime, nodes, counts, expected)
        print(f"F{prime} named {dict(counts)} PASS", flush=True)
        if smoke:
            continue
        name, n, edges, budget, nodes, expected = field_sensitive_case(prime)
        coefficient_counts = Counter()
        compare(name, n, edges, budget, prime, nodes, coefficient_counts, expected)
        print(f"F{prime} field-sensitive {dict(coefficient_counts)} PASS", flush=True)
        path_counts = Counter()
        join_counts = Counter()
        for n in range(5):
            universe = tuple(combinations(range(n), 2))
            path = path_decomposition(n)
            join = split_decomposition((2, 3), (0,), (1,)) if n == 4 else None
            for mask in range(1 << len(universe)):
                edges = frozenset(edge for i, edge in enumerate(universe) if mask >> i & 1)
                for budget in (0, 1):
                    name = f"n={n} mask={mask} budget={budget}"
                    compare(name, n, edges, budget, prime, path, path_counts)
                    if join is not None and (0, 1) not in edges:
                        compare(f"join {name}", n, edges, budget, prime, join, join_counts)
        print(f"F{prime} all small graphs path {dict(path_counts)} PASS", flush=True)
        print(f"F{prime} all small graphs join {dict(join_counts)} PASS", flush=True)


if __name__ == "__main__":
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("--smoke", action="store_true", help="run only the named regressions")
    run(parser.parse_args().smoke)
