#+private
package main

import "core:container/queue"
import "core:fmt"
import "core:math"
import "core:os"
import "core:slice"
import "core:strconv"
import "core:strings"
import "core:testing"
import "core:unicode/utf8"

main :: proc() {
	context.allocator = context.temp_allocator
	fmt.println("tests:")
	input, _ := os.read_entire_file("./6_test.txt", context.temp_allocator)
	// fmt.printfln("part1 naive: %v", day6_naive(string(input)))

	input, _ = os.read_entire_file("./6_input.txt", context.temp_allocator)
	fmt.println("real input:")
	fmt.printfln(
		"part1 naive: %v",
		day6_naive(string(input)),
	)
}

day6_naive :: proc(input: string) -> (result: int) {
	input := strings.trim_space(input)

	max_num := day6_find_max_number(input)

	connect_table := make([dynamic][dynamic]int, max_num + 1) // so if max number is n arr[n] can be used

	// parse input
	for line in strings.split_lines(input) {
		split_res := strings.split(line, "-")
		from, ok := strconv.parse_int(split_res[0])
		if (!ok) {
			fmt.panicf("Error when parsing left side of input line, line: %v", line)
		}

		for num_str in strings.split(split_res[1], ",") {
			to, ok := strconv.parse_int(num_str)
			if (!ok) {
				fmt.panicf(
					"Error when parsing right side of input line, line: %v, num_str: %v",
					line,
					num_str,
				)
			}
			append_if_not_exist(&connect_table[from], to)
			append_if_not_exist(&connect_table[to], from)
		}
	}
	// fmt.println(connect_table)

	// find corners
	corners := make([dynamic]int, 0, 4)
	for edges, i in connect_table {
		if len(edges) == 2 {append(&corners, i)}
	}
	// fmt.println(corners)

  // find edges of corner[0] (not opposite)
  edges_num := make([dynamic]int, 0, 2)
  opposite_num: int
  distances: [3]int
  for corner, i in corners[1:] {
    _, distances[i] = find_center_and_distance_num(&connect_table, max_num, corners[0], corner)
  }

  max_distance := math.max(distances[0], distances[1], distances[2])
  for distance, i in distances {
    if distance != max_distance {
      append(&edges_num, corners[i+1])
    } else {
      opposite_num = corners[i+1]
    }
  }

  centers: [2]int

  centers[0], _ = find_center_and_distance_num(&connect_table, max_num, corners[0], edges_num[0])
  centers[1], _ = find_center_and_distance_num(&connect_table, max_num, edges_num[1], opposite_num)

  result, _ = find_center_and_distance_num(&connect_table, max_num, centers[0], centers[1])

	return
}

find_center_and_distance_num :: proc(connect_table: ^[dynamic][dynamic]int, max_num: int, from: int, to: int) -> (center: int, distance: int) {
	Path_Node :: struct {
		num:  int,
		path: []int,
	}
	paths := make([dynamic]Path_Node, 0, 3)
	q: queue.Queue(Path_Node)
	queue.init(&q)
	queue.append(&q, Path_Node{from, {}})
	visited := make(map[int]bool, max_num)
  visited[from] = true

  final_path: []int
	for q.len > 0 {
		curr_node := queue.pop_front(&q)
		fmt.printfln("visiting: %v", curr_node)

    if curr_node.num == to {
      final_path = curr_node.path
      break
    }

		for edge_num in connect_table[curr_node.num] {
			// fmt.println(edge_num)
			if edge_num not_in visited {
				// fmt.printfln("skip: %v", edge_num)
				// continue
				new_path := make([]int, len(curr_node.path) + 1)
				copy(new_path, curr_node.path)
				new_path[len(curr_node.path)] = curr_node.num
				new_node := Path_Node{edge_num, new_path}
				queue.append(&q, new_node)
        visited[edge_num] = true
				// fmt.printfln("appended: %v\n", new_node)
			}
		}
	}

	center = final_path[len(final_path) / 2]
  distance = len(final_path)
  return 
}

append_if_not_exist :: proc(array: ^[dynamic]int, elem: int) {
	exist := false
	for v in array {
		if v == elem {exist = true}
	}
	if !exist {
		append(array, elem)
	}
}

day6_find_max_number :: proc(input: string) -> (max: int) {
	max = 0
	for line in strings.split_lines(input) {
		split_res := strings.split(line, "-")
		from: int
		{
			from, ok := strconv.parse_int(split_res[0])
			if (!ok) {
				fmt.panicf("Error when parsing left side of input line, line: %v", line)
			}
			if from > max {max = from}
		}

		{
			for num_str in strings.split(split_res[1], ",") {
				to, ok := strconv.parse_int(num_str)
				if (!ok) {
					fmt.panicf(
						"Error when parsing right side of input line, line: %v, num_str: %v",
						line,
						num_str,
					)
				}
				if to > max {max = to}
			}
		}
	}
	return
}

@(test)
day_5_part1 :: proc(t: ^testing.T) {
	// testing.expect_value(t, day5_naive("???")[0], 1)

	free_all(context.temp_allocator)
}

@(test)
day_5_part_2 :: proc(t: ^testing.T) {
}
