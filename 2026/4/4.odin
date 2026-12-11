#+private
package main

import "core:fmt"
import "core:os"
import "core:strings"
import "core:testing"
import "core:unicode/utf8"

main :: proc() {
	fmt.println("tests:")
	// input, _ := os.read_entire_file("./4/input.txt", context.temp_allocator)
	fmt.println(day4_naive("rvyrvyrvy")[0])
	fmt.println(day4_naive("?rv")[0])
	fmt.println(day4_naive("o??v???y")[0])
	fmt.println(day4_naive("??bg?v??")[0])
	fmt.println(day4_naive("??b?????")[0])
	fmt.println(day4_naive("???")[0])
	// fmt.println(day4_naive(string(input)))

	input, _ := os.read_entire_file("./4/input.txt", context.temp_allocator)
	fmt.println("real:")
	fmt.println("input: ", day4_naive(string(input)))
}

day4_naive :: proc(input: string) -> (result: [2]int) {
	get_minimum_period :: proc(input: string) -> (result: int) {
		code := strings.trim_space(input)

		loop: for period in 1 ..= len(code) {
			valid := true
			for substr_idx in 0 ..< period {
				char_map := make(map[rune]int, context.temp_allocator)
				for i := substr_idx; i < len(code); i += period {
					char := utf8.rune_at(code, i)
					if char != '?' {
						char_map[char] += 1
					}
				}

				if len(char_map) > 1 {
					valid = false
					break
				}
			}

			if valid {
        result = period
        break
			}
		}

    return
	}

  for line in strings.split_lines(strings.trim_space(input)) {
    min_period := get_minimum_period(line)
    result[0] += min_period
  }

  input_joined := strings.join(strings.split_lines(input, context.temp_allocator), "", context.temp_allocator)

  result[1] = get_minimum_period(input_joined)

  return
}

@(test)
day_4_part1 :: proc(t: ^testing.T) {
	testing.expect_value(t, day4_naive("rvyrvyrvy")[0], 3)
	testing.expect_value(t, day4_naive("?rv")[0], 2)
	testing.expect_value(t, day4_naive("o??v???y")[0], 5)
	testing.expect_value(t, day4_naive("??bg?v??")[0], 4)
	testing.expect_value(t, day4_naive("??b?????")[0], 1)
	testing.expect_value(t, day4_naive("???")[0], 1)

	free_all(context.temp_allocator)
}

@(test)
day_4_part_2 :: proc(t: ^testing.T) {
}
