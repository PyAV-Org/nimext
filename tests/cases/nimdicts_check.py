import sys
import nimdicts as m

for _ in range(100):
    o = []
    got = m.given(o, lambda **kw: kw)
    assert got == ({"a": {"b": 1, "c": 2}}, {"a": {"b": "x"}}, [{"a": 1}, {"b": 2}],
                   (2, {"a": 1}), {"dflt": 1}, True, {"meta": {"a": 1}},
                   {"b": (1, {"z": 1}), "d": {"q": 1}}, 11), got
    # (a dict of the literal; a list of tuples of an array that is none)
    assert o == [{"a": 1}, [(7, 1), (7, 2)]], o
    got = m.expected()
    assert got == ({"a": 1}, {"b": 2}, {"n": 12}, {"n": -1}, {"n": 1}, {"n": 1},
                   {"n": 1}, {"n": 2}, {"n": 1}, {"a": 1}, {"a": 1, "t": 1}), got
    k = m.K(3)
    assert (k.info, k.both()) == ({"n": 3, "t": "y"}, {"n": 3})
assert m.byType() == 2135
print("nimdicts: checked")
