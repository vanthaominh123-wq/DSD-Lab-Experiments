"""vcd_table.py - values of signals in given cycles, sampled in the middle of the cycle (own helper, Lab 8 report)
usage: python vcd_table.py <vcd> <c0> <c1> sig1 sig2 ...   (names without the top scope; prints hex)"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.argv, args = sys.argv[:1] + ["."], sys.argv[1:]
from plot_lab8 import parse          # plot_lab8 only plots under __main__
names, vals, _ = parse(args[0])
def at(var, t):
    code, w = names[var]
    v = "x"
    for tt, vv in vals[code]:
        if tt > t: break
        v = vv
    return "%X" % int(v, 2) if "x" not in v and "z" not in v else v
for c in range(int(args[1]), int(args[2]) + 1):
    t = 10 * c + 10                  # cycle c spans (10c+5, 10c+15]
    print(c, " ".join(at(s, t) for s in args[3:]))
