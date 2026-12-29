"""Exact rational vector-minimax witness and finite rank witness."""
from fractions import Fraction as Q
from itertools import combinations, product
points = ((Q(-1),Q(0)),(Q(1),Q(0)),(Q(0),Q(3,2)))
def d2(a,b):
    return sum((x-y)**2 for x,y in zip(a,b))
pairs = [d2(a,b) for a,b in combinations(points,2)]
assert sorted(pairs)==[Q(13,4),Q(13,4),Q(4)]
assert d2((0,0),points[2])==Q(9,4)>1
center=(Q(0),Q(5,12))
radius=Q(13,12)
assert [d2(center,p) for p in points]==[radius**2]*3
# Exact finite grid sanity check; proof of global optimality is in README.
samples=list(product((Q(i,12) for i in range(-24,25)),repeat=2))
assert min(max(d2(x,p) for p in points) for x in samples)==radius**2
def rank(mask):
    return int(mask==3)
assert all(rank(s)<=rank(t) for s,t in product(range(4),repeat=2) if s&t==s)
s,t=1,2
union,inter=s|t,s&t
assert rank(union)+rank(inter)>rank(s)+rank(t)
interaction=rank(union)-max(rank(s),rank(t))
overlap=min(rank(s),rank(t))-rank(inter)
assert (interaction,overlap)==(1,0)
print("squared_distances",pairs,"minimax_radius",radius,"grid_centers",len(samples),"rank_interaction",interaction,"rank_overlap",overlap)
print("COMPUTATION_PASS: exact scoped witnesses only")
