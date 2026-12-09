package day7

import "core:fmt"
import "core:unicode/utf8"
import "core:strconv"

Coord :: [2]int

Location :: string

IsAt :: struct {
  pos: Coord
}

IsBetween :: struct {
  a: Location,
  b: Location,
}

IsFrom :: struct {
  relative: Coord,
  from: Location,
}

Hint :: union {
  IsAt,
  IsBetween,
  IsFrom,
}


Hints :: map[Location] Hint

data := #load("inputs")

parseNum :: proc (d: []u8, index: ^int) -> int {
  numRunes : [dynamic; 10]rune
  i := index^
  for '0' <= data[i] && data[i] <= '9' || data[i] == '+' || data[i] == '-' {
    append(&numRunes, cast(rune)d[i])
    i += 1
  }
  str := utf8.runes_to_string(numRunes[:], allocator=context.temp_allocator)
  num, ok := strconv.parse_int(str)
  assert(ok)
  index^ = i
  return num
}

parseLoc :: proc(d: []u8, index: ^int) -> string {
  locRunes : [dynamic; 10]rune
  i := index^
  for 'A' <= data[i] && data[i] <= 'Z' {
    append(&locRunes, cast(rune)data[i])
    i += 1
  }
  loc := utf8.runes_to_string(locRunes[:], allocator=context.temp_allocator)
  index^ = i
  return loc
}

assertParserStr :: proc(d: []u8, index: ^int, str: string) {
  for c in str {
    assert(cast(rune)d[index^] == c)
    index^ += 1
  }
}

parser :: proc () -> Hints {
  hints := make(Hints, 771)
  i := 0
  for i < len(data)  {
    loc := parseLoc(data, &i)
    fmt.println(loc)

    assertParserStr(data, &i, " is ")

    switch data[i] {
    case '-', '+':
      //B is +17,-161 from A
      x := parseNum(data, &i)
      assertParserStr(data, &i, ",")
      y := parseNum(data, &i)
      assertParserStr(data, &i, " from ")
      from := parseLoc(data, &i)
      hints[loc] = IsFrom{{x,y}, from}
      assertParserStr(data, &i, "\n")
    case 'a':
      //E is at 10379,13888
      assertParserStr(data, &i, "at ")
      x := parseNum(data, &i)
      assertParserStr(data, &i, ",")
      y := parseNum(data, &i)

      hints[loc] = IsAt{ {x,y}}
      assertParserStr(data, &i, "\n")
    case 'b':
      //D is between E and B
      assertParserStr(data, &i, "between ")
      locA := parseLoc(data, &i)
      assertParserStr(data, &i, " and ")
      locB := parseLoc(data, &i)
      hints[loc] = IsBetween{locA, locB}
      assertParserStr(data, &i, "\n")
    }

  }
  return hints
}

calLocation :: proc (hints: Hints, loc: Location, saved: ^map[Location]Coord) -> Coord {
  if loc in saved {
    return saved[loc]
  }
  hint := hints[loc]
  switch h in hint {
  case IsAt:
    saved[loc] = h.pos
    return h.pos
  case IsBetween:
    pa := calLocation(hints, h.a, saved)
    pb := calLocation(hints, h.b, saved)
    newP := (pa + pb) / 2
    saved[loc] = newP
    return newP
  case IsFrom:
    pa := calLocation(hints, h.from, saved)
    newP := h.relative + pa
    saved[loc] = newP
    return newP
  }
  return {0,0}
}

main :: proc () {
  hints := parser()
  save := make(map[Location]Coord, 100)
  coord := calLocation(hints, "X", &save)
  free_all(context.temp_allocator)
  fmt.println(coord)

}
