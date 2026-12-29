# An object of one of Python's own classes has that class's attributes and
# no other: a `str` has no `foobar`, whatever `str` it is.
proc strs(a: PyStr; b: OrNone[PyStr]; s: string): PyObject {.def.} =
  let parts = a.parition(":")
  let ok = a.partition(":")
  (parts, ok, a.foobar, b.foobar, s.uper(), a.upper())

proc others(l: PyListOf[PyStr]; d: PyDict; i: PyInt; t: PyTuple; o: PyObject): PyObject {.def.} =
  l.apend("x")
  l.append("x")
  (d.itms(), d.items(), i.bit_lenght(), i.bit_length(), t.cnt, t.count(1), o.anything)
