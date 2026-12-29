## `sizeof` is an `int`, as Nim's: it is no `cint` and no `csize_t` without
## a conversion.
proc malloc(size: csize_t): pointer {.importc, header: "<stdlib.h>".}
proc room(n: cint): cint =
  let bytes: cint = 9 * sizeof(int32)
  let p = malloc(n * sizeof(int64))
  bytes
