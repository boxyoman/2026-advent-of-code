package day2

import "core:fmt"
import "base:intrinsics"


Waypoint :: enum u8 {
  red = 1,
  orange,
  yellow,
  green,
  blue,
  violet
}

distance :: proc(cur:Waypoint, next:Waypoint) -> u32 {
  if next <= cur {
    return 6 + (cast(u32)next - cast(u32)cur)
  } else {
    return cast(u32)next - cast(u32)cur
  }
}

data := #load("input.txt")

parse :: proc(r: rune) -> (w: Waypoint, ok : bool) {
  ok = true
  switch r {
    case 'r':
      w = Waypoint.red
    case 'o':
      w = Waypoint.orange
    case 'y':
      w = Waypoint.yellow
    case 'g':
      w = Waypoint.green
    case 'b':
      w = Waypoint.blue
    case 'v':
      w = Waypoint.violet
    case :

      ok = false
  }
  return
}

part1 :: proc() -> bool {
  str := transmute(string)data
  cur := Waypoint.red
  dist : u32 = 0
  for r in str {
    if r == 0xa {
      continue
    }
    next := parse(r) or_return
    dist += distance(cur, next)
    cur = next
  }
  fmt.println(dist)
  return true
}


part2 :: proc() -> bool {
  str := transmute(string)data
  counts := [Waypoint]u32 {
    .red = 0,
    .orange = 0,
    .yellow = 0,
    .green = 0,
    .blue = 0,
    .violet = 0,
  }
  for r in str {
    if r == 0xa {
      continue
    }
    waypoint := parse(r) or_return
    counts[waypoint] += 1
  }
  prev := Waypoint.red
  dist := counts[Waypoint.red] * 6

  for cur := Waypoint.violet; cur != Waypoint.red; cur = cast(Waypoint)(cast(u8)cur - 1) {
    if counts[cur] == 0 {
      continue
    } else {
      change := distance(prev, cur)
      countDist := (counts[cur] - 1) * 6
      dist += change + countDist
      prev = cur
    }
  }

  fmt.println(dist)
  return true
}

main :: proc () {
  result := part2()
  if result {
    fmt.println("success")
  } else {
    fmt.println("failure")
  }
}
