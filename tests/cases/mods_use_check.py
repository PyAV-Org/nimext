import gc
import mods_base
import mods_use

c = mods_base.Counter(3)
assert mods_use.bumped(c, 2) == 5 and mods_use.countOf(c) == 5
s = mods_use.Stepper(10)
assert isinstance(s, mods_base.Counter)
assert mods_use.bumped(s, 2) == 20 and mods_use.bumped(s, 1) == 30
assert mods_use.kindOf(c) == "counter" and mods_use.kindOf(s) == "stepper"
assert mods_base.nameOf(s) == "stepper" and s.kind() == "stepper"
assert mods_use.cleared(s) == 0 and mods_use.bumped(s, 1) == 10
assert mods_use.doubled(4) == 9
assert mods_use.labelled(5) == "<5>"
assert mods_use.positive(3) == 3
try:
    mods_use.positive(0)
except ValueError as e:
    assert str(e) == "not positive: 0"
else:
    raise AssertionError("no ValueError")
try:
    mods_use.countOf("x")
except TypeError:
    pass
else:
    raise AssertionError("no TypeError")
# (a subclass holds objects as its base does: the collector sees them)
mods_use.tagged(s, s)
assert gc.is_tracked(s)
del s
gc.collect()
assert mods_use.spanned() == (6, "span", [1, 2])
assert mods_use.remember(5) == 2 and mods_base.historyOf() == [1, 5]
assert mods_use.limited(100) == 8 and mods_use.limited(3) == 3
assert mods_use.registered("a", 1) == {"a": 1}
assert mods_use.summed(c, 4) == 6
class HasLabel:
    def label(self): return "its own"
    def __str__(self): return "h"
assert mods_use.labeled(HasLabel()) == "<h>"
assert mods_use.labeled(3) == "<3>"
assert mods_use.retagged(7) == (1, "bb:a:7")
_s = mods_use.sealedHere(4)
assert type(_s).__name__ == "Sealed" and _s.n == 5
_s = mods_use.sealedSubHere()
assert type(_s) is mods_use.SealedHere and (_s.n, _s.m) == (0, 3)
try:
    mods_use.SealedHere()
    raise AssertionError("made")
except TypeError:
    pass
assert mods_use.area(3, 4) == 15
assert mods_use.counterMade(4, "t") == (4, "t")
assert mods_use.handedOn(1) == 20203
s = mods_use.seedOf(3)
assert type(s) is mods_base.Seed and (s.n, s.tag, s.seen) == (3, "s", ["seed"])
for make, args in ((mods_use.sproutOf, (4, "t")), (mods_use.sproutAny, (4, "t")),
                   (mods_use.Sprout, (4, "t"))):
    p = make(*args)
    assert type(p) is mods_use.Sprout, make
    assert (p.n, p.tag, p.grown, p.seen) == (4, "t", 8, ["seed", "sprout", "init"]), make
p = mods_use.sproutLit()
assert (p.n, p.tag, p.grown) == (7, "lit", 14)
assert mods_use.sproutWide(9).grown == 18
for call, args, exc in ((mods_use.seedOf, (-1,), ValueError), (mods_use.sproutOf, (-1, "t"), ValueError),
                        (mods_use.sproutAny, ("x", "t"), TypeError), (mods_use.sproutAny, (1, 2), TypeError),
                        (mods_use.sproutAny, (1, None), TypeError), (mods_use.sproutWide, (2 ** 40,), OverflowError)):
    try:
        call(*args)
    except exc:
        pass
    else:
        raise AssertionError((call, args))
gc.collect()
t = mods_use.tightOf(5, "nm")
assert type(t) is mods_use.Tight and t.w == 5 and t.got == ((5, "nm"), {}), t.got
assert t.got == mods_use.Tight(5, "nm").got
assert mods_use.hardOf(3).w == 4 == mods_use.Hard(3, "h").w
O = mods_base.Opted
assert mods_use.optedOf(1) == (O(1).got, O(1, 2).got, O(1, 2, False, "n").got, O(1, 2, False, "n", 5, 6).got)
assert mods_use.optedOf(1)[0] == (1, 7, True, "dflt", None, 3)
assert mods_use.sizeTruths([], (), {}, b"", None) == [0, 0, 0, 0, 0]
assert mods_use.sizeTruths([0], (0,), {0: 0}, b"\0", {}) == [1, 1, 1, 1, 0]
assert mods_use.sizeTruths([0], (0,), {0: 0}, b"\0", {1: 1}) == [1, 1, 1, 1, 1]
p = mods_use.sproutNew(4, "t")
q = mods_use.Sprout.__new__(mods_use.Sprout, 4, "t")
assert type(p) is mods_use.Sprout and (p.n, p.tag, p.grown, p.seen) == (q.n, q.tag, q.grown, q.seen)
assert (p.n, p.tag, p.grown, p.seen) == (4, "t", 0, ["seed", "sprout"])
assert mods_use.hardNew(3).w == 4
try:
    mods_use.sproutNew(-1, "t")
except ValueError:
    pass
else:
    raise AssertionError("a seed below zero")
r = mods_use.Rack()
a, b = mods_use.seedOf(1), mods_use.seedOf(2)
r.put(a); r.put(b)
assert r.at(0) is a and r.at(1) is b and r.at(-1) is b and r.tagAt(1) == "s"
assert r.last() is b
assert mods_use.pick((5, 6), 1) == 6 and mods_use.pick((5, 6), -2) == 5
for call, args in ((r.at, (2,)), (r.at, (-3,)), (r.tagAt, (9,)), (mods_use.pick, ((5,), 1))):
    try:
        call(*args)
    except IndexError:
        pass
    else:
        raise AssertionError((call, args))
print("mods_use: all checks passed")
