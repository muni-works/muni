#!/usr/bin/env python3
"""Power of E2's filed pass rule by simulation (no dependencies).

Rule (ipse docs/prereg/2026-11-e2-sleep-ab.md s6): one-sided exact Wilcoxon signed-rank
on per-block (R - P) at p < 0.05, AND median difference > 0.1. Differences are drawn
normal with a true mean delta and an assumed SD. The SD of the block difference is
unknown; these rows are assumptions, not measurements.
"""
import random
import statistics as st


def crit(n, a=0.05):
    d = [1] + [0] * (n * (n + 1) // 2)
    for k in range(1, n + 1):
        for s in range(len(d) - 1, k - 1, -1):
            d[s] += d[s - k]
    t, c = 2**n, 0
    for w in range(len(d) - 1, -1, -1):
        c += d[w]
        if c / t > a:
            return w + 1


def wplus(x):
    o = sorted(range(len(x)), key=lambda i: abs(x[i]))
    return sum(r + 1 for r, i in enumerate(o) if x[i] > 0)


random.seed(1)
N = 40000
for n in (10, 20):
    W = crit(n)
    for delta, sd in ((0.1, 1), (0.1, 0.5), (0.1, 0.25), (0.1, 0.1), (0.2, 0.25)):
        p = j = 0
        for _ in range(N):
            x = [random.gauss(delta, sd) for _ in range(n)]
            ok = wplus(x) >= W
            p += ok
            j += ok and st.median(x) > 0.1
        print(f"blocks={n} delta={delta} sd={sd} wilcoxon={p/N:.3f} with_median={j/N:.3f}")
