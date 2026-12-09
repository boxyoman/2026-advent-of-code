package day8

import "core:fmt"
import vmem "core:mem/virtual"


findR :: proc (
  oldStr: []u8,
  n: int,
  start: int,
  length: int,
) -> []u8 {
  str := make([dynamic]u8, 0, start+length+1)
  for c in oldStr {
    append(&str, c)
  }

  n := 1
  for len(str) <= start + length {
    fmt.println(len(str))
    toAdd := str[n-1:n-1+n]
    #reverse for c in toAdd {
      append(&str, c)
    }
    n += 1
  }
  return str[start-1:start-1+length]

}

find :: proc(seed: string, start: int, length: int) -> string{
  return transmute(string)findR(transmute([]u8)seed, 1, start, length)
}

main :: proc () {
  // pass := find("abcde", 60, 8)
  pass := find("bdmwrvhq", 1514, 16)
  fmt.println(pass)
}
