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
	input, _ := os.read_entire_file("./6/test.txt", context.temp_allocator)
	// fmt.printfln("part1 naive: %v", day6_naive(string(input)))
	// fmt.printfln("part1 2bfs: %v", day6_2bfs_part1(string(input)))

	input, _ = os.read_entire_file("./6/input.txt", context.temp_allocator)
	fmt.println("real input:")
	// fmt.printfln(
	// 	"part1 naive: %v",
	// 	day6_naive(string(input)),
	// )
	fmt.printfln("part2 2bfs: %v", day6_2bfs_part2(string(input)))
	fmt.printfln("part2 matrix: %v", day6_matrix_rotation(string(input)))
}

day6_naive :: proc(input: string) -> (result: int) {
	connect_table, max_num := parse_input(input)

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
			append(&edges_num, corners[i + 1])
		} else {
			opposite_num = corners[i + 1]
		}
	}

	centers: [2]int

	centers[0], _ = find_center_and_distance_num(&connect_table, max_num, corners[0], edges_num[0])
	centers[1], _ = find_center_and_distance_num(
		&connect_table,
		max_num,
		edges_num[1],
		opposite_num,
	)

	result, _ = find_center_and_distance_num(&connect_table, max_num, centers[0], centers[1])

	return
}

day6_2bfs_part1 :: proc(input: string) -> (result: int) {
	connect_table, max_num := parse_input(input)

	// find corners
	corners := make([dynamic]int, 0, 4)
	for edges, i in connect_table {
		if len(edges) == 2 {append(&corners, i)}
	}
	// fmt.println(corners)

	distances: [2][dynamic]int
	distances[0] = make([dynamic]int, max_num + 1, max_num + 1)
	distances[1] = make([dynamic]int, max_num + 1, max_num + 1)

	update_manhattan_distance(&connect_table, &distances[0], max_num, corners[0])
	// fmt.println("corners[0]: ", corners[0])
	// fmt.println("distances[0]: ", distances[0])

	side_corner: int
	min_len := 9999
	for corner in corners[1:] {
		if distances[0][corner] < min_len {
			side_corner = corner
			min_len = distances[0][corner]
		}
	}
	// fmt.println("side_corner: ", side_corner)

	update_manhattan_distance(&connect_table, &distances[1], max_num, side_corner)
	// fmt.println("distances[1]: ", distances[1])

	// construct coordinate map, coord
	side := distances[0][side_corner] + 1
	coord := make([][]int, side)
	for i in 0 ..< side {
		coord[i] = make([]int, side)
	}
	// fmt.println(len(coord[0]))

	for i in 0 ..< side {
		for num in 1 ..= max_num {
			if distances[0][num] + distances[1][num] == 2 * i + side - 1 {
				row := i
				col := distances[0][num] - i
				// fmt.println(num, row, col)
				coord[row][col] = num
			}
		}
	}

	result = coord[side / 2][side / 2]

	return
}

day6_2bfs_part2 :: proc(input: string) -> (result: [2]int) {
	connect_table, max_num := parse_input(input)

	// find corners
	corners := make([dynamic]int, 0, 4)
	for edges, i in connect_table {
		if len(edges) == 2 {append(&corners, i)}
	}
	// fmt.println(corners)

	distances: [2][dynamic]int
	distances[0] = make([dynamic]int, max_num + 1, max_num + 1)
	distances[1] = make([dynamic]int, max_num + 1, max_num + 1)

	update_manhattan_distance(&connect_table, &distances[0], max_num, corners[0])
	// fmt.println("corners[0]: ", corners[0])
	// fmt.println("distances[0]: ", distances[0])

	side_corner: int
	min_len := 9999
	for corner in corners[1:] {
		if distances[0][corner] < min_len {
			side_corner = corner
			min_len = distances[0][corner]
		}
	}
	// fmt.println("side_corner: ", side_corner)

	update_manhattan_distance(&connect_table, &distances[1], max_num, side_corner)
	// fmt.println("distances[1]: ", distances[1])

	// construct coordinate map, coord
	side := distances[0][side_corner] + 1
	coord := make([][]int, side)
	for i in 0 ..< side {
		coord[i] = make([]int, side)
	}
	// fmt.println(len(coord[0]))

	c1, c2, c3, c2026: [2]int
	for i in 0 ..< side {
		for num in 1 ..= max_num {
			if distances[0][num] + distances[1][num] == 2 * i + side - 1 {
				row := i
				col := distances[0][num] - i
				// fmt.println(num, row, col)
				coord[row][col] = num
				switch num {
				case 1:
					c1 = {row, col}
				case 2:
					c2 = {row, col}
				case 3:
					c3 = {row, col}
				case 2026:
					c2026 = {row, col}
				}
			}
		}
	}
	// fmt.println("coord: ", coord)
	// fmt.println(c1, c2, c3, c2026)

	// relative positions for correct orientation for num 1, 2, 3
	p1: [2]int = {47, 30}
	p2: [2]int = {29, 59}
	p3: [2]int = {56, 35}
	p2026: [2]int

	// barycentric coordinates, inspired by:
	// https://www.reddit.com/r/adventofcode/comments/1yemd86/2026_day_6_my_solution_to_day_6_visualized/
	// area = (bx - ax)(cy - ay) - (by - ay)(cx - ax)
	// P = (w1P1 + w2P2 + w3P3) / (w1 + w2 + w3)
	// NOTE: in my code, col is x, row is y, we switch x and y
	w1 := area2(c2026, c2, c3)
	w2 := area2(c1, c2026, c3)
	w3 := area2(c1, c2, c2026)
	// fmt.println(w1, w2, w3)

	p2026 = (w1 * p1 + w2 * p2 + w3 * p3) / (w1 + w2 + w3)

	result = p2026

	return
}

day6_matrix_rotation :: proc(input: string) -> (result: [2]int) {
	connect_table, max_num := parse_input(input)

	// find corners
	corners := make([dynamic]int, 0, 4)
	for edges, i in connect_table {
		if len(edges) == 2 {append(&corners, i)}
	}
	// fmt.println(corners)

	distances: [2][dynamic]int
	distances[0] = make([dynamic]int, max_num + 1, max_num + 1)
	distances[1] = make([dynamic]int, max_num + 1, max_num + 1)

	update_manhattan_distance(&connect_table, &distances[0], max_num, corners[0])
	// fmt.println("corners[0]: ", corners[0])
	// fmt.println("distances[0]: ", distances[0])

	side_corner: int
	min_len := 9999
	for corner in corners[1:] {
		if distances[0][corner] < min_len {
			side_corner = corner
			min_len = distances[0][corner]
		}
	}
	// fmt.println("side_corner: ", side_corner)

	update_manhattan_distance(&connect_table, &distances[1], max_num, side_corner)
	// fmt.println("distances[1]: ", distances[1])

	side := distances[0][side_corner] + 1

	points: [4][3]int // homogeneous coordinate (2D to 3D)
	found := 0
	found_2026 := false
	find_points: for i in 0 ..< side {
		for num in 1 ..= max_num {
			if distances[0][num] + distances[1][num] == 2 * i + side - 1 {
				row := i
				col := distances[0][num] - i
				// fmt.println(num, row, col)
				if num == 1 || num == 2 || num == 3 {
					points[num - 1] = {row, col, 1}
					found += 1
				} else if num == 2026 {
					points[3] = {row, col, 1}
					found_2026 = true
				}
				if found >= 3 && found_2026 {
					break find_points
				}
			}
		}
	}
	// fmt.println("coord: ", coord)
	// fmt.println(points[0], points[1], points[2], points[3])

	Matrix_Op :: enum {
		Noop,
		Rotate,
		Flip_H, // rotate and flip
		Flip_V, // rotate and flip
	}

	// Matrix transformations with homogenous coordinate
	// rotation around the center of the grid
	t1 := matrix[3, 3]int{
		1, 0, -(side/2),
		0, 1, -(side/2),
		0, 0, 1,
	}
	r := matrix[3, 3]int{
		0, 1, 0,
		-1, 0, 0,
		0, 0, 1,
	}
	t2 := matrix[3, 3]int{
		1, 0, side/2,
		0, 1, side/2,
		0, 0, 1,
	}
	r90 := t2 * r * t1

	// reflect
	reflect_v := matrix[3, 3]int{
		1, 0, 0,
		0, -1, 0,
		0, 0, 1,
	}
	reflect_h := matrix[3, 3]int{
		-1, 0, 0,
		0, 1, 0,
		0, 0, 1,
	}
	flip_h := t2 * reflect_h * t1
	flip_v := t2 * reflect_v * t1

	// list of operations to try
	operations :: []Matrix_Op {
		.Noop,
		.Rotate,
		.Rotate,
		.Rotate,
		.Flip_H,
		.Rotate,
		.Rotate,
		.Rotate,
		.Flip_V,
		.Rotate,
		.Rotate,
		.Rotate,
		.Flip_H,
		.Rotate,
		.Rotate,
		.Rotate,
	}

	// test positions (in homogeneous coordinate)
	test_points: [3][3]int = {{47, 30, 1}, {29, 59, 1}, {56, 35, 1}}

	m := matrix[3, 3]int{
		1, 0, 0,
		0, 1, 0,
		0, 0, 1,
	}

	for operation in operations {
		switch operation {
		case .Noop:
		case .Rotate:
			m = r90 * m
		case .Flip_H:
			m = flip_h * r90 * m
		case .Flip_V:
			m = flip_v * r90 * m
		}

		// assume point 1 is correct
		// we make a translation matrix based on this point
		// then, check the other two point

		p1 := m * points[0]
    fmt.println("Op: ", operation)
    fmt.println("point 0:", points[0])
    fmt.println("p1     :", p1)
		final_translation := matrix[3, 3]int{
			1, 0, test_points[0].x - p1.x,
			0, 1, test_points[0].y - p1.y,
			0, 0, 1,
		}

		ok := true
		for i in 1 ..< 3 {
			fmt.println(final_translation * m * points[i])
			if final_translation * m * points[i] != test_points[i] {
				ok = false
				break
			}
		}

		if ok {
			// solution found
			pos := final_translation * m * points[3] // apply the transformation matrix to the point
			result = pos.xy
			break
		}
	}

	return
}

parse_input :: proc(input: string) -> (result: [dynamic][dynamic]int, max_num: int) {
	input := strings.trim_space(input)

	max_num = day6_find_max_number(input)

	result = make([dynamic][dynamic]int, max_num + 1) // so if max number is n arr[n] can be used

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
			append_if_not_exist(&result[from], to)
			append_if_not_exist(&result[to], from)
		}
	}
	return
}

// area = (bx - ax)(cy - ay) - (by - ay)(cx - ax)
area2 :: proc(a, b, c: [2]int) -> int {
	return (b.y - a.y) * (c.x - a.x) - (b.x - a.x) * (c.y - a.y)
}

update_manhattan_distance :: proc(
	connect_table: ^[dynamic][dynamic]int,
	distances: ^[dynamic]int,
	max_num: int,
	from: int,
) {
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
	distances[from] = 0

	final_path: []int
	for q.len > 0 {
		curr_node := queue.pop_front(&q)
		// fmt.printfln("visiting: %v", curr_node)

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
				distances[edge_num] = len(new_path)
				// fmt.printfln("appended: %v\n", new_node)
			}
		}
	}

	return
}

find_center_and_distance_num :: proc(
	connect_table: ^[dynamic][dynamic]int,
	max_num: int,
	from: int,
	to: int,
) -> (
	center: int,
	distance: int,
) {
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
day_6_part1 :: proc(t: ^testing.T) {
	// testing.expect_value(t, day5_naive("???")[0], 1)

	free_all(context.temp_allocator)
}

@(test)
day_6_part_2 :: proc(t: ^testing.T) {
}
