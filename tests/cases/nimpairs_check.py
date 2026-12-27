import nimpairs as m

for _ in range(20):
    assert m.infoCount() == 5
    assert (m.infoOf("x"), m.infoOf("yy"), m.infoOf("zz")) == ("P", "Q", "?")
    assert m.infoTable("x") and not m.infoTable("yy") and not m.infoTable("n")
    assert m.inListed("p") and not m.inListed("q") and not m.inListed("n")
    assert m.localPairs(2) == 6
# (and Python's, where they can be)
assert m.pyNames() == {"a": 1, "b": 2}
assert m.pyDict(None) == {"a": None, "b": (1, "t"), "c": [1, 2]}
# a `pairs` loop that unpacks its value
for _ in range(100):
    assert m.tablePairs(4) == "a=x4b=yy56", m.tablePairs(4)
    assert m.orderedPairs(2) == "3threec32;1onec14;", m.orderedPairs(2)
    assert m.seqPairs(1) == "0a11b20a11b2", m.seqPairs(1)
# `{k: v}` outside a `def` proc
assert m.pairsOutside(3) == ("a id=p3 w=2b n=3 m=x29", {"n": 3, "twice": 6}, {"n": 3}), m.pairsOutside(3)
assert m.pairsOutside(0)[1] == {"zero": 0}
assert m.sizes == [("small", 1), ("big", 9)]   # (the module's attribute: a list of the pairs)
assert (m.strPairFind("c"), m.strPairFind("z")) == ("d", "true")
print("ok")
