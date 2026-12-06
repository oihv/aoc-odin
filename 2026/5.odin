#+private
package main

import "core:container/queue"
import "core:fmt"
import "core:math"
import "core:slice"
import "core:strconv"
import "core:strings"
import "core:testing"
import "core:unicode/utf8"

main :: proc() {
	context.allocator = context.temp_allocator
	fmt.println("tests:")
	// fmt.printfln("part1 naive: %v", day5_naive("[9] [*9] [/2] [1->9] [oct] [bksp]", false))
	// fmt.printfln("part1 bfs: %v", day5_bfs("[9] [*9] [/2] [1->9] [oct] [bksp]"))
	// fmt.printfln("part2 naive: %v", day5_naive("[9] [*9] [/2] [1->9] [oct] [bksp]", true))
	// fmt.printfln("part2 bfs: %v", day5_bfs("[9] [*9] [/2] [1->9] [oct] [bksp]", true))

	// input, _ := os.read_entire_file("./4_input.txt", context.temp_allocator)
	fmt.println("real input:")
	// fmt.printfln(
	// 	"part1: %v",
	// 	day5_naive("[0->2] [bksp] [4] [oct] [1->9] [/2] [*8] [*5] [9]", false),
	// )
	fmt.printfln(
		"part2: %v",
		day5_bfs("[0->2] [bksp] [4] [oct] [1->9] [/2] [*8] [*5] [9]", true),
	)
}

Button_Type :: enum {
	Ins,
	Mul,
	Div,
	Rep, // replace
	Oct,
	Bksp,
}

Button :: struct {
	num:         int,
	num_replace: int,
	type:        Button_Type,
}

parse_buttons :: proc(input: string) -> [dynamic]Button {
	input := strings.trim_space(input)
	buttons := make([dynamic]Button, context.temp_allocator)

	for word in strings.split(input, " ", context.temp_allocator) {
		button: Button

		switch utf8.rune_at(word, 1) {
		case '*':
			{
				button.type = .Mul
				button.num, _ = strconv.parse_int(utf8.runes_to_string({utf8.rune_at(word, 2)}))
			}
		case '/':
			{
				button.type = .Div
				button.num, _ = strconv.parse_int(utf8.runes_to_string({utf8.rune_at(word, 2)}))
			}
		case 'o':
			{
				button.type = .Oct
			}
		case 'b':
			{
				button.type = .Bksp
			}
		case:
			{
				if utf8.rune_at(word, 2) == '-' {
					button.type = .Rep
					button.num, _ = strconv.parse_int(
						utf8.runes_to_string({utf8.rune_at(word, 1)}),
					)
					button.num_replace, _ = strconv.parse_int(
						utf8.runes_to_string({utf8.rune_at(word, 4)}),
					)
				} else {
					button.type = .Ins
					button.num, _ = strconv.parse_int(
						utf8.runes_to_string({utf8.rune_at(word, 1)}),
					)
				}
			}
		}
		append(&buttons, button)
	}

	return buttons
}

// brute force didnt work for part 2
day5_naive :: proc(input: string, is_part2: bool) -> (result: int) {
	buttons := parse_buttons(input)

	possible_numbers := make(map[int]bool, context.temp_allocator)

	max_buttons_chosen := 3
	if is_part2 {max_buttons_chosen = len(buttons)}
	for i in 1 ..= max_buttons_chosen {
		for idxs in choose_indexs_generate(len(buttons), i) {
			temp_buttons := make([dynamic]Button, context.temp_allocator)
			for idx in idxs {
				append(&temp_buttons, buttons[idx])
			}
			// fmt.println(idxs)
			possible_numbers[process_buttons(temp_buttons[:], is_part2)] = true
		}
	}

	nums := make([dynamic]int, context.temp_allocator)
	for k, _ in possible_numbers {
		append(&nums, k)
		result += k
	}

	slice.sort(nums[:])
	fmt.println(nums)

	return
}

Value_Node :: struct {
	num:         int,
	buttons_idx: []int,
}

day5_bfs :: proc(input: string, is_part2 := false) -> (result: int) {
	buttons := parse_buttons(input)

	q: queue.Queue(Value_Node)
	queue.init(&q)
  queue.append(&q, Value_Node{0, {}})

	possible_nums := make(map[int]int, 10_000) // map num to number of buttons pressed to get to that number
	possible_nums[0] = 0

	for q.len > 0 {
		curr_node := queue.pop_front(&q)
		if !is_part2 && len(curr_node.buttons_idx) >= 3 {
			continue
		}

		for button, idx in buttons {
			new_num := process_buttons({button}, is_part2, init_num = curr_node.num)

			if new_num in possible_nums && possible_nums[new_num] <= len(curr_node.buttons_idx) + 1 {
        continue
			}

			new_idxs := make([]int, len(curr_node.buttons_idx) + 1)
			copy(new_idxs, curr_node.buttons_idx)
			new_idxs[len(curr_node.buttons_idx)] = idx
			new_node := Value_Node{new_num, new_idxs}

      // fmt.println(curr_node.num, new_node)

      possible_nums[new_num] = len(new_node.buttons_idx)
			queue.append(&q, new_node)
		}
	}

	// nums := make([dynamic]int, context.temp_allocator)
	for k, v in possible_nums {
    // append(&nums, k)
    result += k
	}

	// slice.sort(nums[:])
	// fmt.println(nums)

	return
}

to_octal :: proc "contextless" (num: int) -> (result: int) {
	num := num

	mult := 1

	for i := 0; num > 0; i += 1 {
		result += num % 8 * mult
		num /= 8
		mult *= 10
	}

	return result
}

@(test)
to_octal_test :: proc(t: ^testing.T) {
	testing.expect_value(t, 23, to_octal(19))
	testing.expect_value(t, 173, to_octal(123))
	// Zero and small numbers
	testing.expect_value(t, 0, to_octal(0))
	testing.expect_value(t, 1, to_octal(1))
	testing.expect_value(t, 2, to_octal(2))
	testing.expect_value(t, 7, to_octal(7))

	// First digit rollover (8 needs two octal digits)
	testing.expect_value(t, 10, to_octal(8))
	testing.expect_value(t, 11, to_octal(9))
	testing.expect_value(t, 17, to_octal(15))

	// Second digit rollover (64 = 8^2)
	testing.expect_value(t, 20, to_octal(16))
	testing.expect_value(t, 77, to_octal(63))
	testing.expect_value(t, 100, to_octal(64))
	testing.expect_value(t, 101, to_octal(65))

	// Third digit rollover (512 = 8^3)
	testing.expect_value(t, 777, to_octal(511))
	testing.expect_value(t, 1000, to_octal(512))
	testing.expect_value(t, 1001, to_octal(513))

	// Fourth digit rollover (4096 = 8^4)
	testing.expect_value(t, 7777, to_octal(4095))
	testing.expect_value(t, 10000, to_octal(4096))

	// Powers of 8, spot checks
	testing.expect_value(t, 10, to_octal(8)) // 8^1
	testing.expect_value(t, 100, to_octal(64)) // 8^2
	testing.expect_value(t, 1000, to_octal(512)) // 8^3
	testing.expect_value(t, 10000, to_octal(4096)) // 8^4

	// A few arbitrary values
	testing.expect_value(t, 12, to_octal(10))
	testing.expect_value(t, 24, to_octal(20))
	testing.expect_value(t, 52, to_octal(42))
	testing.expect_value(t, 111, to_octal(73))
	testing.expect_value(t, 1750, to_octal(1000)) // 1*512 + 7*64 + 5*8 + 0
	testing.expect_value(t, 7777, to_octal(4095)) // all 7s, max 4-digit
}

process_buttons :: proc(buttons: []Button, is_part2 := false, init_num := 0) -> (result: int) {
	result = init_num
	for button in buttons {
		new_result: int
		switch button.type {
		case .Ins:
			{
				if result == 0 {new_result = button.num} else {
					num_digits: int = math.count_digits_of_base(result, 10)
					buf1 := make([dynamic]byte, num_digits, context.temp_allocator)
					result_str := strconv.write_int(buf1[:], i64(result), 10)
					// fmt.println(result_str)

					buf2: [1]byte
					num_str := strconv.write_int(buf2[:], i64(button.num), 10)
					// fmt.println(num_str)

					new_num_str := strings.concatenate(
						{result_str, num_str},
						context.temp_allocator,
					)
					// fmt.println(new_num_str)

					new_result, _ = strconv.parse_int(new_num_str)
				}
			}
		case .Mul:
			new_result = result * button.num
		case .Div:
			new_result = result / button.num
		case .Rep:
			{
				num_digits: int = math.count_digits_of_base(result, 10)

				buf1 := make([dynamic]byte, num_digits, context.temp_allocator)
				result_str := strconv.write_int(buf1[:], i64(result), 10)

				buf2: [1]byte
				num_str := strconv.write_int(buf2[:], i64(button.num), 10)

				buf3: [1]byte
				replace_str := strconv.write_int(buf3[:], i64(button.num_replace), 10)

				new_num_str, _ := strings.replace(
					result_str,
					num_str,
					replace_str,
					-1,
					context.temp_allocator,
				)

				new_result, _ = strconv.parse_int(new_num_str)
			}
		case .Oct:
			{
				new_result = to_octal(result)
			}
		case .Bksp:
			{
				num_digits: int = math.count_digits_of_base(result, 10)

				if num_digits == 1 {
					new_result = 0
				} else {
					buf1 := make([dynamic]byte, num_digits, context.temp_allocator)
					result_str := strconv.write_int(buf1[:], i64(result), 10)

					new_num_str, _ := strings.substring(result_str, 0, num_digits - 1)

					new_result, _ = strconv.parse_int(new_num_str)
				}
				// fmt.printfln("bksp: before: %v, after: %v", result, new_result)
			}
		}

		if is_part2 {
			num_digits := math.count_digits_of_base(new_result, 10)
			if num_digits <= 4 {
				result = new_result
			}
		} else if !is_part2 {
			result = new_result
		}
	}
	// fmt.println(init_num, buttons, result)

	return
}

choose_indexs_generate :: proc(from: int, n: int) -> [dynamic][]int {
	result := make([dynamic][]int, context.temp_allocator)
	if from == 0 || n == 0 {return result}

	total := 1
	for _ in 0 ..< n {total *= from}

	for c in 0 ..< total {
		tuple := make([]int, n, context.temp_allocator)
		rem := c
		for d in 0 ..< n {
			tuple[d] = rem % from
			rem /= from
		}
		append(&result, tuple)
	}
	return result
}

@(test)
day_5_part1 :: proc(t: ^testing.T) {
	// testing.expect_value(t, day5_naive("???")[0], 1)

	free_all(context.temp_allocator)
}

@(test)
day_5_part_2 :: proc(t: ^testing.T) {
}
