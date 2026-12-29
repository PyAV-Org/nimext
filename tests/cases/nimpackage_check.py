"""A nimble package's module is compiled from its Nim."""
import nimpackage as m

assert m.sums([1, 2, 3]) == [6, 7, 3, -1], m.sums([1, 2, 3])
assert m.sums([]) == [0, 7, 0, -1], m.sums([])
