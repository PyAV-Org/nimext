"""`std/random` gives what native Nim 2.4.4 gives."""
import json

import nimrandom as m

# (what the same procs give when Nim itself compiles them)
want = json.loads(r'''[
"25 0 3 615448038416",
"0.7505506731751772 -1.649663426146617 true 117 k",
"@[2, 4, 1, 5, 8, 3, 6, 7] 4 30 5",
"c 1.6531317299402828",
"39 2 0.16967205746774505 15507637008998547406",
"@[\"x\", \"w\", \"y\", \"z\"] y -51 12.394995090540359",
"5760178745369012820 2",
"5 -5 3 628725156542",
"0.5081582462353749 -0.2715683820828785 false 234 i",
"@[4, 6, 3, 5, 7, 1, 8, 2] 4 10 5",
"c 1.103745651568542",
"11 0 0.2736779892732526 13883911507955678219",
"@[\"w\", \"x\", \"z\", \"y\"] z 75 11.161874104154403",
"1639134087596282536 7"
]''')
got = m.seeded(42) + m.own(7) + m.seeded(-3) + m.own(123456789012345)
assert len(got) == len(want), (len(got), len(want))
for i, (g, w) in enumerate(zip(got, want)):
    assert g == w, (i, g, w)

# (seeded by the system: in range, and one run is not the next)
a, b = m.unseeded(8), m.unseeded(8)
assert all(0 <= x <= 1_000_000_000 for x in a + b), (a, b)
assert a != b, (a, b)
