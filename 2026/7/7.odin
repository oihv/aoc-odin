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

main :: proc() {
	context.allocator = context.temp_allocator
	fmt.println("tests:")
	input, _ := os.read_entire_file("./7/test.txt", context.temp_allocator)
	// fmt.printfln("part1 naive: %v", day7_naive(string(input)))
	// fmt.printfln("part1 2bfs: %v", day6_2bfs_part1(string(input)))

	input, _ = os.read_entire_file("./7/input.txt", context.temp_allocator)
	fmt.println("real input:")
	fmt.printfln("part1 naive: %v", day7_naive(string(input)))
	fmt.printfln("part1 part2 gaussian: %v", day7_gaussian(string(input)))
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
		// fmt.println("stack: ", stack)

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

// c1x + c2y + .. = con
Formula :: struct {
	coe: map[string]f64, // coefficients
	con: [2]f64, // constant
}

// inspired by:
// github.com/morpholon @ r/adventofcode 2026 Day 7 Solution Post
day7_gaussian :: proc(input: string) -> (result: [2][2]f64) {
	// fmt.println("formulas: ", formulas)

	formulas1 := parse_input(input)
	formulas2 := parse_input(input)

	// find variables
	variables := make(map[string]struct{})
	for formula in formulas1 {
		for variable in formula.coe {
			variables[variable] = {}
		}
	}

	// fmt.println("formulas_copy: ", formulas_copy)

	result[0] = gaussian_eliminate_target(&formulas1, variables, "SHOVEL")
	result[1] = gaussian_eliminate_target(&formulas2, variables, "X")

	return
}

// parse input into formulas (equations)
parse_input :: proc(input: string) -> [dynamic]Formula {
	input := strings.trim_space(input)

	lines := strings.split_lines(input)
	formulas := make([dynamic]Formula, len(lines))

	for line in lines {
		split_is_res := strings.split(line, "is")
		curr := strings.trim_space(split_is_res[0])

		split_space_res := strings.split(strings.trim_space(split_is_res[1]), " ")

		coe := make(map[string]f64)
		switch split_space_res[0] {
		case "at":
			pos_str := strings.split(split_space_res[1], ",")
			pos_x, _ := strconv.parse_f64(pos_str[0])
			pos_y, _ := strconv.parse_f64(pos_str[1])
			coe[curr] = 1
			append(&formulas, Formula{coe, {pos_x, pos_y}})
		case "between":
			coe[curr] = 2
			coe[split_space_res[1]] = -1
			coe[split_space_res[3]] = -1
			append(&formulas, Formula{coe, {0, 0}})
		case:
			// relative
			pos_str := strings.split(split_space_res[0], ",")
			pos_x, _ := strconv.parse_f64(pos_str[0])
			pos_y, _ := strconv.parse_f64(pos_str[1])
			coe[curr] = 1
			coe[split_space_res[2]] = -1
			append(&formulas, Formula{coe, {pos_x, pos_y}})
		}
	}

	return formulas
}

gaussian_eliminate_target :: proc(
	formulas: ^[dynamic]Formula,
	variables: map[string]struct{},
	target: string,
) -> (
	result: [2]f64,
) {
	for variable in variables {
		if variable == target {continue}
		donor_idx := -1
		for i in 0 ..< len(formulas) {
			donor := formulas[i]
			if variable not_in donor.coe {continue}
			donor_idx = i
			donor_coe := donor.coe[variable]
			for j in 0 ..< len(formulas) {
				if i == j {continue}
				recipient := &formulas[j]
				if variable not_in recipient.coe {continue}
				recipient_coe := recipient.coe[variable]
				// fmt.println("variable: ", variable)
				// fmt.println("donor: ", donor)
				// fmt.println("before: ", recipient)
				for donor_variable, d_v_coe in donor.coe {
					recipient.coe[donor_variable] =
						recipient.coe[donor_variable] - d_v_coe * recipient_coe / donor_coe
					if recipient.coe[donor_variable] ==
					   0 {delete_key(&recipient.coe, donor_variable)}
				}
				recipient.con = recipient.con - donor.con * recipient_coe / donor_coe
				// delete_key(&recipient.coe, variable) // NOTE: I don't think it's needed, since it will be handled when doing the donor
				// fmt.println("after: ", recipient)
			}
			break
		}

		if donor_idx >= 0 {
			unordered_remove(formulas, donor_idx)
		}
	}

	for formula in formulas {
		if target not_in formula.coe {continue}
		result = formula.con / formula.coe[target]
		break
	}

	return
}

@(test)
gaussian_elimination :: proc(t: ^testing.T) {
	context.allocator = context.temp_allocator
	eq1 := map[string]f64 {
		"x" = 1,
		"y" = 1,
		"z" = -1,
	}
	eq2 := map[string]f64 {
		"x" = 2,
		"y" = -1,
		"z" = 1,
	}
	eq3 := map[string]f64 {
		"x" = -1,
		"y" = 2,
		"z" = 2,
	}

	formulas := [dynamic]Formula{{eq1, {-2, 0}}, {eq2, {5, 0}}, {eq3, {1, 0}}}
	variables := map[string]struct{} {
		"x" = {},
		"y" = {},
		"z" = {},
	}
	testing.expect_value(t, gaussian_eliminate_target(&formulas, variables, "z"), {2, 0})

	free_all(context.temp_allocator)
}

@(test)
day_7_part1 :: proc(t: ^testing.T) {
	// testing.expect_value(t, day5_naive("???")[0], 1)

	free_all(context.temp_allocator)
}

@(test)
day_7_part_2 :: proc(t: ^testing.T) {
}
