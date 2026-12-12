#+private
#+feature dynamic-literals
package main

import "core:container/queue"
import "core:fmt"
import "core:math"
import "core:math/linalg"
import "core:os"
import "core:slice"
import "core:strconv"
import "core:strings"
import "core:testing"
import "core:unicode/utf8"

Trace :: enum {
	Obstruction, // #
	Damaged, // .
	Vertical, // |
	Horizontal, // -
	DownRight, // F
	DownLeft, // 7
	UpRight, // L
	UpLeft, // J
}

Direction :: enum {
	Up,
	Right,
	Down,
	Left,
}

Tile :: struct {
	trace:        Trace,
	// possible_dir: map[Direction]struct{},
	possible_dir: bit_set[Direction],
}

main :: proc() {
	context.allocator = context.temp_allocator
	fmt.println("tests:")
	input, _ := os.read_entire_file("./9/test1.txt", context.temp_allocator)
	fmt.printfln("part1 naive: %v", day9_naive(string(input)))
	input, _ = os.read_entire_file("./9/test2.txt", context.temp_allocator)
	fmt.printfln("part1 naive: %v", day9_naive(string(input)))

	input, _ = os.read_entire_file("./9/input.txt", context.temp_allocator)
	fmt.println("real input:")
	fmt.printfln("part1 naive: %v", day9_naive(string(input)))
	// fmt.printfln("part2 naive: %v", day9_naive(string(input), true))
}

idx :: proc(x, y: int, size: [2]int) -> int {
  return y * size.x + x
}

parse_input :: proc(input: string) -> (result: #soa[dynamic]Tile, size: [2]int) {
	input := strings.trim_space(input)

	lines := strings.split_lines(input)

	size = [2]int{len(lines), utf8.rune_count_in_string(lines[0])}

	// assume that input is a grid
	// grid := make([][]Tile, size.y)
	// for i in 0 ..< size.y {
	// 	grid[i] = make([]Tile, size.x)
	// 	for &tile in grid[i] {
	// 		tile.possible_dir = make(map[Direction]struct{})
	// 	}
	// }
  grid := make(#soa[dynamic]Tile, size.x * size.y)

	for line, y in lines {
		for char, x in line {
			trace: Trace
			switch char {
			case '#':
				trace = .Obstruction
			case '.':
				trace = .Damaged
			case '|':
				trace = .Vertical
			case '-':
				trace = .Horizontal
			case 'F':
				trace = .DownRight
			case '7':
				trace = .DownLeft
			case 'L':
				trace = .UpRight
			case 'J':
				trace = .UpLeft
			case:
				fmt.panicf("Unrecognized char: %v", char)
			}
			// grid[y][x].trace = trace
			grid[idx(x, y, size)].trace = trace
		}
	}

	result = grid

	return
}

day9_naive :: proc(input: string) -> (result: int) {
	grid, size := parse_input(input)
	// fmt.println(grid)

	update_exist := true
	for update_exist {
		update_exist = false
		for y in 0 ..< size.y {
			for x in 0 ..< size.x {
				for i in 0 ..< 2 { 	// loop twice, once to consider only undamaged trace, and one to also account damaged
					if grid[idx(x, y, size)].trace == .Damaged {
						if i == 0 {
							update_possible_dir_undamaged(&grid, size, {x, y})
						} else {
							update_possible_dir_damaged(&grid, size, {x, y})
						}

						if card(grid[idx(x, y, size)].possible_dir) == 2 {
							update_exist = true
							update_trace(&grid, size, {x, y})
						}
						// fmt.println(grid[y][x].possible_dir, grid[y][x].trace)
						// fmt.println(grid[idx(x,y,size)].possible_dir, grid[idx(x,y,size)].trace)
					}
				}
			}
		}
	}
	// print_grid(grid)

	result = calculate_time_cost(grid, size)

	return
}

update_possible_dir_damaged :: proc(grid: ^#soa[dynamic]Tile, size, pos: [2]int) {
	// clear(&grid[pos.y][pos.x].possible_dir)
  grid[idx(pos.x, pos.y, size)].possible_dir = {}

	if pos.x - 1 >= 0 { 	// left
		#partial switch grid[idx(pos.x - 1, pos.y, size)].trace {
		case .Damaged, .Horizontal, .UpRight, .DownRight:
			grid[idx(pos.x, pos.y, size)].possible_dir += {.Left}
		}
	}; if pos.x + 1 < size.x { 	// right
		#partial switch grid[idx(pos.x + 1, pos.y, size)].trace {
		case .Damaged, .Horizontal, .UpLeft, .DownLeft:
			grid[idx(pos.x, pos.y, size)].possible_dir += {.Right}
		}
	}; if pos.y - 1 >= 0 { 	// up
		#partial switch grid[idx(pos.x, pos.y - 1, size)].trace {
		case .Damaged, .Vertical, .DownRight, .DownLeft:
			grid[idx(pos.x, pos.y, size)].possible_dir += {.Up}
		}
	}; if pos.y + 1 < size.y { 	// down
		#partial switch grid[idx(pos.x, pos.y + 1, size)].trace {
		case .Damaged, .Vertical, .UpRight, .UpLeft:
			grid[idx(pos.x, pos.y, size)].possible_dir += {.Down}
		}
	}
}

update_possible_dir_undamaged :: proc(grid: ^#soa[dynamic]Tile, size, pos: [2]int) {
	// clear(&grid[pos.y][pos.x].possible_dir)
  grid[idx(pos.x, pos.y, size)].possible_dir = {}

	if pos.x - 1 >= 0 { 	// left
		#partial switch grid[idx(pos.x - 1, pos.y, size)].trace {
		case .Horizontal, .UpRight, .DownRight:
			grid[idx(pos.x, pos.y, size)].possible_dir += {.Left}
		}
	}; if pos.x + 1 < size.x { 	// right
		#partial switch grid[idx(pos.x + 1, pos.y, size)].trace {
		case .Horizontal, .UpLeft, .DownLeft:
			grid[idx(pos.x, pos.y, size)].possible_dir += {.Right}
		}
	}; if pos.y - 1 >= 0 { 	// up
		#partial switch grid[idx(pos.x, pos.y - 1, size)].trace {
		case .Vertical, .DownRight, .DownLeft:
			grid[idx(pos.x, pos.y, size)].possible_dir += {.Up}
		}
	}; if pos.y + 1 < size.y { 	// down
		#partial switch grid[idx(pos.x, pos.y + 1, size)].trace {
		case .Vertical, .UpRight, .UpLeft:
			grid[idx(pos.x, pos.y, size)].possible_dir += {.Down}
		}
	}
}

update_trace :: proc(grid: ^#soa[dynamic]Tile, size, pos: [2]int) {
	if Direction.Up in grid[idx(pos.x, pos.y, size)].possible_dir && Direction.Down in grid[idx(pos.x, pos.y, size)].possible_dir {
		grid[idx(pos.x, pos.y, size)].trace = .Vertical
	} else if Direction.Left in grid[idx(pos.x, pos.y, size)].possible_dir && Direction.Right in grid[idx(pos.x, pos.y, size)].possible_dir {
		grid[idx(pos.x, pos.y, size)].trace = .Horizontal
	} else if Direction.Down in grid[idx(pos.x, pos.y, size)].possible_dir && Direction.Right in grid[idx(pos.x, pos.y, size)].possible_dir {
		grid[idx(pos.x, pos.y, size)].trace = .DownRight
	} else if Direction.Down in grid[idx(pos.x, pos.y, size)].possible_dir && Direction.Left in grid[idx(pos.x, pos.y, size)].possible_dir {
		grid[idx(pos.x, pos.y, size)].trace = .DownLeft
	} else if Direction.Up in grid[idx(pos.x, pos.y, size)].possible_dir && Direction.Right in grid[idx(pos.x, pos.y, size)].possible_dir {
		grid[idx(pos.x, pos.y, size)].trace = .UpRight
	} else if Direction.Up in grid[idx(pos.x, pos.y, size)].possible_dir && Direction.Left in grid[idx(pos.x, pos.y, size)].possible_dir {
		grid[idx(pos.x, pos.y, size)].trace = .UpLeft
	}
}

calculate_time_cost :: proc(grid: #soa[dynamic]Tile, size: [2]int) -> (result: int) {
	for y in 0 ..< size.y {
		for x in 0 ..< size.x {
			base: int
			#partial switch grid[idx(x, y, size)].trace {
			case .Vertical:
				base = 2
			case .Horizontal:
				base = 3
			case .DownRight:
				base = 5
			case .DownLeft:
				base = 7
			case .UpRight:
				base = 11
			case .UpLeft:
				base = 13
			}

			result += base * (1 + y + x * 1000)
		}
	}

	return
}

@(test)
time_cost_test :: proc(t: ^testing.T) {
	context.allocator = context.temp_allocator
	input, _ := os.read_entire_file("./9/test_count.txt", context.allocator)
	grid, size := parse_input(string(input))
	cost := calculate_time_cost(grid, size)
	testing.expect_value(t, cost, 50104)

	free_all(context.temp_allocator)
}

print_grid :: proc(grid: ^#soa[dynamic]Tile, size: [2]int) {
	for y in 0 ..< size.y {
		for x in 0 ..< size.x {
			char: string
			switch grid[idx(x,y,size)].trace {
			case .Obstruction:
				char = "#"
			case .Damaged:
				char = "."
			case .Vertical:
				char = "|"
			case .Horizontal:
				char = "-"
			case .DownRight:
				char = "F"
			case .DownLeft:
				char = "7"
			case .UpRight:
				char = "L"
			case .UpLeft:
				char = "J"
			}
			fmt.print(char)
		}
		fmt.println()
	}
}

@(test)
day_7_part1 :: proc(t: ^testing.T) {
	context.allocator = context.temp_allocator

	input, _ := os.read_entire_file("./9/test1.txt", context.temp_allocator)
	testing.expect_value(t, day9_naive(string(input)), 290521)
	input, _ = os.read_entire_file("./9/test2.txt", context.temp_allocator)
	testing.expect_value(t, day9_naive(string(input)), 1853455)
	input, _ = os.read_entire_file("./9/input.txt", context.temp_allocator)
	testing.expect_value(t, day9_naive(string(input)), 7966856582)

	free_all(context.temp_allocator)
}

@(test)
day_7_part_2 :: proc(t: ^testing.T) {
}
