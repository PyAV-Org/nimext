"""`&"..."` and `fmt"..."` give what native Nim 2.4.4's `std/strformat` gives."""
import json

import nimstrformat as m

# (what the same procs give when Nim itself compiles them)
want = json.loads(r'''[
"42 and hi 3.14159",
"42 and hi 3.14159",
"[    42] [42    ] [  42  ] [   hi] [hi   ] [  hi  ]",
"[****42] [---hi---] [000042] [+42] [ 42] [-0042]",
"2a 2A 101010 52 0x2a 0b101010 00101010 42",
"3.14    3.142 3.141590e+00 3.1e+00 3.14159 3.14    | +3.1 000003.142",
"3.14159 1.0 1e+20 0.30000000000000004",
"43 2 hihi    85 (42, \"hi\") @[42, 1]",
"x=42 s=hi x + 1 = 43",
"{lit} 42 }{",
"h h    | hi",
"a true true h",
"42 \"q\" hi",
"4242",
"a42bhi",
"dark (x: 1, y: 2) [1, 2] {'a', 'b'} (a: 42, b: \"hi\") @[\"hi\", \"hi\"] true",
"k:007:x=7"
]''')
got = m.basics(42, "hi", 3.14159) + [m.viaPlain(7, "k")]
assert len(got) == len(want), (len(got), len(want))
for i, (g, w) in enumerate(zip(got, want)):
    assert g == w, (i, g, w)
assert m.suffixed(150) == "pitch:1.5|151|x", m.suffixed(150)
assert m.nimFormats(4, "a.mp4") == 'chain id=chain4 p=a.mp4 w=004chain4a "4" \\nx "4" yq4big4', m.nimFormats(4, "a.mp4")
assert m.nimFormats(1, "b").endswith("q1small")
assert m.constFormats() == 'See site at https://x.y (007)|n="7" \\d|made thing', m.constFormats()
