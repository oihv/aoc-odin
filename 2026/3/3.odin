#+private
#+feature dynamic-literals
package main

import "core:fmt"
import "core:os"
import "core:strings"
import "core:testing"

main :: proc() {
	fmt.println("tests:")
	input, _ := os.read_entire_file("./3/test1.txt", context.temp_allocator)
	fmt.println(day3_naive(string(input)))
	input, _ = os.read_entire_file("./3/test2.txt", context.temp_allocator)
	fmt.println(day3_naive(string(input)))
	input, _ = os.read_entire_file("./3/test3.txt", context.temp_allocator)
	fmt.println(day3_naive(string(input)))
	input, _ = os.read_entire_file("./3/test4.txt", context.temp_allocator)
	fmt.println(day3_naive(string(input)))

	input, _ = os.read_entire_file("./3/input.txt", context.temp_allocator)
	fmt.println("input: ", day3_naive(string(input)))
	// input, _ = os.read_entire_file("./3_input.txt", context.temp_allocator)
	// fmt.println(day3_naive(string(input)))
	// fmt.println(day_3_part2_naive(string(input)))
}

// check the lower part of the square
check_square :: proc(
	tree_map: ^[]rune,
	row: int,
	col: int,
	rows: int,
	cols: int,
	distance: [2]int,
) -> bool {
	down_left := [2]int{col - distance.y, row + distance.x}
	if down_left.x < 0 || down_left.y >= rows {
		// fmt.println("down left out of range")
		return false
	}

	down_right := [2]int{down_left.x + distance.x, down_left.y + distance.y}
	if down_right.y >= rows {
		// fmt.println("down right out of range")
		return false
	}

	if tree_map[down_left.y * rows + down_left.x] != '#' {
		// fmt.println("down left no #")
		return false
	} else if tree_map[down_right.y * rows + down_right.x] != '#' {
		// fmt.println("down right no #")
		return false
	}

	return true
}

day3_naive :: proc(input: string) -> (result: [2]int) {
	lines := strings.split_lines(strings.trim_space(input))

	cols := len(lines[0])
	rows := len(lines)

	tree_map := make([]rune, rows * cols)

	for line, row in lines {
		for char, col in line {
			tree_map[row * rows + col] = char
		}
	}

	for row in 0 ..< rows - 1 {
		for col in 0 ..< cols - 1 {
			if tree_map[row * rows + col] == '#' {
				// part 1 only
				// for right_tree_col in col + 1 ..< cols {
				// 	if tree_map[row * rows + right_tree_col] == '#' {
				// 		size := right_tree_col - col
				// 		if check_square(&tree_map, row, col, rows, cols, size) {
				// 			result += 1
				// 		}
				// 	}
				// }

				// part 2 + 1 (implicit)
				for right_tree_row in row ..< rows {
					for right_tree_col in col + 1 ..< cols {
						if tree_map[right_tree_row * rows + right_tree_col] == '#' {
							distance := [2]int{right_tree_col - col, right_tree_row - row}

							if check_square(&tree_map, row, col, rows, cols, distance) {
                if distance.y == 0 {result[0] += 1}
								result[1] += 1
							}
						}
					}
				}
			}
		}
	}

	return
}

// this functions naively assumes that all input have all colors
day_3_part2_naive :: proc(input: string) -> (result: int) {
	count_map := map[rune]int {
		'r' = 0,
		'o' = 0,
		'y' = 0,
		'g' = 0,
		'b' = 0,
		'v' = 0,
	}

	for char in strings.trim_space(input) {
		count_map[char] += 1
	}

	result += count_map['r'] * 6

	delete_key(&count_map, 'r')

	result += 5 * 5 // change of color distance

	for k, v in count_map {
		result += (v - 1) * 6
	}

	return
}

@(test)
day_3_part1 :: proc(t: ^testing.T) {
	for i in 1 ..= 4 {
		input, _ := os.read_entire_file(fmt.tprintf("./3_test%v.txt", i), context.temp_allocator)
		testing.expect_value(t, day3_naive(string(input))[0], 1)
	}
	for i in 5 ..= 8 {
		input, _ := os.read_entire_file(fmt.tprintf("./3_test%v.txt", i), context.temp_allocator)
		testing.expect(t, day3_naive(string(input))[0] == 2, fmt.tprint(i))
	}
	input, _ := os.read_entire_file("./3_test9.txt", context.temp_allocator)
	testing.expect_value(t, day3_naive(string(input))[0], 5)
	input, _ = os.read_entire_file("./3_test10.txt", context.temp_allocator)
	testing.expect_value(t, day3_naive(string(input))[0], 30)


	free_all(context.temp_allocator)
}

@(test)
day_3_part_2 :: proc(t: ^testing.T) {
	for i in 1 ..= 3 {
		input, _ := os.read_entire_file(fmt.tprintf("./3_test2_%v.txt", i), context.temp_allocator)
		testing.expect_value(t, day3_naive(string(input))[1], 1)
	}
	input, _ := os.read_entire_file("./3_test2_7.txt", context.temp_allocator)
	testing.expect_value(t, day3_naive(string(input))[1], 6)
	input, _ = os.read_entire_file("./3_test2_4.txt", context.temp_allocator)
	testing.expect_value(t, day3_naive(string(input))[1], 6)
	input, _ = os.read_entire_file("./3_test2_5.txt", context.temp_allocator)
	testing.expect_value(t, day3_naive(string(input))[1], 5)
	input, _ = os.read_entire_file("./3_test2_6.txt", context.temp_allocator)
	testing.expect_value(t, day3_naive(string(input))[1], 196)


	free_all(context.temp_allocator)
}
