package day4

import "core:fmt"


Color :: enum u8 {
  none,
  red,
  orange,
  yellow,
  green,
  blue,
  violet,
}


checkInstructs :: proc (instr :[]Color, line :[]Color) -> bool {
  repeatCheckIndex := 0
  for i := 0; i < len(line); i += 1 {
    color := line[i]
    if repeatCheckIndex == len(instr) {
      repeatCheckIndex = 0
    }
    if color == instr[repeatCheckIndex] || color == Color.none || instr[repeatCheckIndex] == Color.none {
      if instr[repeatCheckIndex] == Color.none {
        instr[repeatCheckIndex] = color
      }
    } else {
      return false
    }
    repeatCheckIndex += 1
  }
  return true

}


data := #load("example2")

load :: proc() -> [dynamic][dynamic]Color   {
  lines := make([dynamic][dynamic]Color, 0, 4050)
  append(&lines, {})
  for d in data {
    switch d {
      case 'r':
        append(&lines[len(lines)-1], .red)
      case 'o':
        append(&lines[len(lines)-1], .orange)
      case 'y':
        append(&lines[len(lines)-1], .yellow)
      case 'g':
        append(&lines[len(lines)-1], .green)
      case 'b':
        append(&lines[len(lines)-1], .blue)
      case 'v':
        append(&lines[len(lines)-1], .violet)
      case '?':
        append(&lines[len(lines)-1], .none)
      case '\n':
        append(&lines, make([dynamic]Color, 0, 24))
      case :
    }
  }
  return lines
}


load2 :: proc() -> [dynamic]Color {
  line := make([dynamic]Color, 0, 4050*24)
  for d in data {
    switch d {
      case 'r':
        append(&line, .red)
      case 'o':
        append(&line, .orange)
      case 'y':
        append(&line, .yellow)
      case 'g':
        append(&line, .green)
      case 'b':
        append(&line, .blue)
      case 'v':
        append(&line, .violet)
      case '?':
        append(&line, .none)
      case :
    }
  }
  return line
}

part1 :: proc() {
  lines := load()
  count := 0
  fmt.println(len(lines))
  for line in lines {
    instr : [dynamic; 24]Color
    for i := 0; i < len(line); i += 1 {
      color := line[i]
      append(&instr, color)

      result := checkInstructs(instr[:], line[:])
      if result {
        break
      } else {
        for j in 0 ..= i {
          instr[j] = line[j]
        }
      }

    }

    count += len(instr)

  }
  fmt.println(count)
}

part2 :: proc() {
  line := load2()
  fmt.println(line)
  instr := make([dynamic]Color, 0, 1000)
  for i := 0; i < len(line); i += 1 {
    color := line[i]
    append(&instr, color)

    result := checkInstructs(instr[:], line[:])
    if result {
      break
    } else {
      for j in 0 ..= i {
        instr[j] = line[j]
      }
    }

  }
  fmt.println(len(instr))
}


main :: proc () {
  part2()

}
