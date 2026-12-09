#+private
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

main :: proc() {
	context.allocator = context.temp_allocator
	fmt.println("tests:")
	input, _ := os.read_entire_file("./7_test.txt", context.temp_allocator)
	fmt.printfln("part1 naive: %v", day7_naive(string(input)))
	// fmt.printfln("part1 2bfs: %v", day6_2bfs_part1(string(input)))

	input, _ = os.read_entire_file("./7_input.txt", context.temp_allocator)
	fmt.println("real input:")
	fmt.printfln(
		"part1 naive: %v",
		day7_naive(string(input)),
	)
	// fmt.printfln("part1 2bfs: %v", day6_2bfs_part1(string(input)))
	// fmt.printfln("part2 2bfs: %v", day6_2bfs_part2(string(input)))
}

At :: struct {
	pos: [2]int,
}

Relative :: struct {
	from: string,
	pos:  [2]int,
}

Between :: struct {
	from: [2]string,
}

Position :: union {
	At,
	Relative,
	Between,
}

day7_naive :: proc(input: string) -> (result: [2]int) {
	input := strings.trim_space(input)

	lines := strings.split_lines(input)

	positions := make(map[string]Position, len(lines))

	for line in lines {
		split_is_res := strings.split(line, "is")
		curr := strings.trim_space(split_is_res[0])

		split_space_res := strings.split(strings.trim_space(split_is_res[1]), " ")

		switch split_space_res[0] {
		case "at":
			pos_str := strings.split(split_space_res[1], ",")
			pos_x, _ := strconv.parse_int(pos_str[0])
			pos_y, _ := strconv.parse_int(pos_str[1])
			positions[curr] = At{{pos_x, pos_y}}
		case "between":
			positions[curr] = Between{{split_space_res[1], split_space_res[3]}}
		case:
			pos_str := strings.split(split_space_res[0], ",")
			pos_x, _ := strconv.parse_int(pos_str[0])
			pos_y, _ := strconv.parse_int(pos_str[1])
			positions[curr] = Relative{split_space_res[2], {pos_x, pos_y}}
		}
	}
	// fmt.println("positions: ", positions)

	stack: queue.Queue(string)
	queue.init(&stack)
	queue.push_back(&stack, "SHOVEL")

	for stack.len > 0 {
		curr_key := queue.pop_back(&stack)
		queue.push_back(&stack, curr_key) // we only want to peek the element
		fmt.println("stack: ", stack)

		curr := &positions[curr_key]
		switch v in curr {
		case At:
			queue.pop_back(&stack)
		case Between:
			both_are_at := true
			pos: [2]Position
			for i in 0 ..< 2 {
				pos[i] = positions[v.from[i]]
				// fmt.println("pos[i]: ", pos[i])
				switch w in pos[i] {
				case At:
				case Between, Relative:
					both_are_at = false
					queue.push_back(&stack, v.from[i])
				}
			}
			if both_are_at {
				new_pos := (pos[0].(At).pos + pos[1].(At).pos) / 2
				curr^ = At{new_pos}
				queue.pop_back(&stack)
			}
		case Relative:
			pos := positions[v.from]
      switch _ in pos {
      case At:
				new_pos := pos.(At).pos + v.pos
				curr^ = At{new_pos}
				queue.pop_back(&stack)
      case Between, Relative:
				queue.push_back(&stack, v.from)
      }
		}
	}

	result = positions["SHOVEL"].(At).pos

	return
}

@(test)
day_7_part1 :: proc(t: ^testing.T) {
	// testing.expect_value(t, day5_naive("???")[0], 1)

	free_all(context.temp_allocator)
}

@(test)
day_7_part_2 :: proc(t: ^testing.T) {
}
