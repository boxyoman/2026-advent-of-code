package day6

import "core:fmt"
import "core:strconv"
import "core:unicode/utf8"

data := #load("input")

PointData :: [dynamic]u16

GridSize :: 41

insertConnection :: proc (field: ^map[u16]PointData, id1, id2:u16) {
  if id1 in field {
    append(&field[id1], id2)
  } else {
    arr := make([dynamic]u16, 0, 4)
    append(&arr, id2)
    field[id1] = arr
  }
  if id2 in field {
    append(&field[id2], id1)
  } else {
    arr := make([dynamic]u16, 0, 4)
    append(&arr, id1)
    field[id2] = arr
  }
}

loadData :: proc (field: ^map[u16]PointData) {
  curNum: [dynamic;4]rune
  curId :u16 = 0
  for d in transmute(string)data {
    switch d {
    case '\n', ',':
      num, ok := strconv.parse_uint(utf8.runes_to_string(curNum[:]))
      assert(ok)
      clear(&curNum)
      insertConnection(field, curId, cast(u16)num)
    case '0' ..= '9':
      append(&curNum, d)
    case '-':
      num, ok := strconv.parse_uint(utf8.runes_to_string(curNum[:]))
      assert(ok)
      clear(&curNum)
      curId = cast(u16)num
    }
  }
}

Corner :: struct {
  id: u16,
  connections: PointData,
}

removeElem :: proc (arr: ^PointData, elem: u16) {
  idx := 0
  for a,i in arr {
    if a == elem {
      idx = i
      break
    }
  }
  unordered_remove(arr, idx)
}


testGrid :: proc(grid: [GridSize][GridSize]u16) -> bool {
  p1 : [2]int = {47,30}
  p2 : [2]int = {29,59}
  p3 : [2]int = {56,35}

  rp1 : [2]int
  for x : int = 0; x < GridSize; x += 1 {
    for y : int = 0; y < GridSize; y += 1 {
      if grid[x][y] == 1 {
        rp1 = {x,y}
        break
      }
    }
  }
  rp2 := rp1 + (p2-p1)
  if rp2.x < 0 || rp2.x >= GridSize || rp2.y < 0 || rp2.y >= GridSize {
    return false
  }
  if grid[rp2.x][rp2.y] != 2 {
    return false
  }
  rp3 := rp1 + p3-p1
  if rp3.x < 0 || rp3.x >= GridSize || rp3.y < 0 || rp3.y >= GridSize {
    return false
  }
  if grid[rp3.x][rp3.y] != 3 {
    return false
  }

  rp2026 : [2]int
  for x := 0; x < GridSize; x += 1{
    for y := 0; y < GridSize; y += 1{
      if grid[x][y] == 2026 {
        rp2026 = {x,y}
        break
      }
    }
  }
  p2026 := p1 + (rp2026-rp1)
  fmt.println(p2026)
  return true
}

rotateGrid :: proc(grid: [GridSize][GridSize]u16, grido: ^[GridSize][GridSize]u16) {
  for x := 0; x < GridSize; x += 1 {
    for y := 0; y < GridSize; y += 1 {
      grido[y][GridSize-1-x] = grid[x][y]
    }
  }
}

flipGrid :: proc(grid: [GridSize][GridSize]u16, grido: ^[GridSize][GridSize]u16) {
  for x := 0; x < GridSize; x += 1 {
    for y := 0; y < GridSize; y += 1 {
      grido[GridSize-1-x][y] = grid[x][y]
    }
  }
}

main :: proc () {
  field := make(map[u16]PointData, GridSize*GridSize)
  loadData(&field)
  fmt.println(field)

  corner: u16
  for key, connections in field {
    if len(connections) == 2 {
      corner = key
    }
  }

  grid: [GridSize][GridSize]u16
  grid[0][0] = corner

  for i := 1; i < GridSize * GridSize; i += 1 {
    x := i % GridSize
    y := i / GridSize
    if x != 0 {
      if y == 0 {
        prevId := grid[y][x-1]
        curId :u16 = 0
        for conId in field[prevId] {
          if(len(field[conId]) < 4) {
            curId = conId
          }
        }
        grid[y][x] = curId
        removeElem(&field[curId], prevId)
        removeElem(&field[prevId], curId)
      } else {
        prevIdx := grid[y][x-1]
        prevIdy := grid[y-1][x]
        curId : u16 = 0
        for conId1 in field[prevIdx] {
          for conId2 in field[prevIdy] {
            if conId1 == conId2 {
              curId = conId1
              break
            }
          }
        }
        assert(curId != 0)
        grid[y][x] = curId
        removeElem(&field[curId], prevIdx)
        removeElem(&field[curId], prevIdy)
        removeElem(&field[prevIdx], curId)
        removeElem(&field[prevIdy], curId)
      }
    } else {
      prevId := grid[y-1][x]
      curId := field[prevId][0]
      grid[y][x] = curId
      removeElem(&field[curId], prevId)
      removeElem(&field[prevId], curId)
    }
  }
  fmt.println(grid[GridSize/2][GridSize/2])

  // Part two is dumb, the grid is 41x41, but it's giving you coordinates
  // outside of that, so you have to translate the grid too, but that's not one
  // of the operations they say you can do. Whatever I'm going to translate the
  // grid too (the translation is done in the test function)
  t := testGrid(grid)

  grid90: [GridSize][GridSize]u16
  rotateGrid(grid, &grid90)
  fmt.println(testGrid(grid90))

  grid180: [GridSize][GridSize]u16
  rotateGrid(grid90, &grid180)
  fmt.println(testGrid(grid180))


  grid270: [GridSize][GridSize]u16
  rotateGrid(grid180, &grid270)
  fmt.println(testGrid(grid270))

  fgrid: [GridSize][GridSize]u16
  flipGrid(grid, &fgrid)
  fmt.println(testGrid(fgrid))

  fgrid90: [GridSize][GridSize]u16
  rotateGrid(fgrid, &fgrid90)
  fmt.println(testGrid(fgrid90))

  fgrid180: [GridSize][GridSize]u16
  rotateGrid(fgrid90, &fgrid180)
  fmt.println(testGrid(fgrid180))


  fgrid270: [GridSize][GridSize]u16
  rotateGrid(fgrid180, &fgrid270)
  fmt.println(testGrid(fgrid270))

}
