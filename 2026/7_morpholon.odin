package main

import "core:fmt"
import "core:strconv"
import "core:os"
import "core:strings"

location :: struct{x, y: f64}
formula :: struct{coe: map[string]f64, cons: location}

parse_instructions :: proc(lines: []string) -> [dynamic]formula {
	output := make([dynamic]formula)
	for line in lines {
		split := strings.split(line, " ")
		defer delete(split)
		node := split[0]
		if split[2] == "at" {
			coords := strings.split(split[3], ",")
			defer delete(coords)
			coords_x, _ := strconv.parse_f64(coords[0])
			coords_y, _ := strconv.parse_f64(coords[1])
			coefficients := make(map[string]f64)
			coefficients[node] = 1
			instruction := formula{coe = coefficients, cons = location{ x = coords_x, y = coords_y }}
			append(&output, instruction)
		}
		else if split[3] == "from" {
			coords := strings.split(split[2], ",")
			defer delete(coords)
			coords_x, _ := strconv.parse_f64(coords[0])
			coords_y, _ := strconv.parse_f64(coords[1])
			coefficients := make(map[string]f64)
			coefficients[node] = 1
			coefficients[split[4]] = -1
			instruction := formula{coe = coefficients, cons = location{x = coords_x, y = coords_y}}
			append(&output, instruction)
		}
		else if split[2] == "between" {
			coefficients := make(map[string]f64)
			coefficients[node] = 2
			coefficients[split[3]] = -1
			coefficients[split[5]] = -1
			instruction := formula{coe = coefficients, cons = location{x = 0, y = 0}}
			append(&output, instruction)
		}
	}
	return output
}

collect_variables :: proc(formulas: [dynamic]formula) -> map[string]struct{} {
	output := make(map[string]struct{})
	for formula in formulas {
		for name in formula.coe {
			output[name] = {}
		}
	}
	return output
}

eliminate_for :: proc(formulas: ^[dynamic]formula, variables: map[string]struct{}, target: string) -> location {
	for variable in variables {
		if variable == target {continue}
		donor_idx := -1
		for i in 0..<len(formulas) {
			donor := formulas[i]
			if variable not_in donor.coe { continue }
			donor_idx = i
			donor_coeff := donor.coe[variable]
			for j in 0..<len(formulas) {
				if j == i {continue}
				recipient := formulas[j]
				if variable not_in recipient.coe { continue }
				recipient_coeff := recipient.coe[variable]
				for donor_variable, d_v_coefficient in donor.coe {
					recipient.coe[donor_variable] = recipient.coe[donor_variable] - recipient_coeff * d_v_coefficient / donor_coeff
					if recipient.coe[donor_variable] == 0 { delete_key(&recipient.coe, donor_variable)}
				}
				recipient.cons.x = recipient.cons.x - donor.cons.x * recipient_coeff / donor_coeff
				recipient.cons.y = recipient.cons.y - donor.cons.y * recipient_coeff / donor_coeff
				formulas[j] = recipient
				delete_key(&recipient.coe, variable)
			}
			break
		}
		if donor_idx >= 0 {
			delete(formulas[donor_idx].coe)
			unordered_remove(formulas, donor_idx)
		}
	}
	for formula in formulas {
		if target not_in formula.coe { continue }
		return location{ x = formula.cons.x / formula.coe[target], y = formula.cons.y / formula.coe[target] }
	}
	return location{x = 1, y = 1}
}

main :: proc() {

	data, err := os.read_entire_file("./7_input.txt", context.allocator)
	if err != nil {
		fmt.eprintln("could not read day7.txt:", err)
		return
	}

	lines := strings.split_lines(strings.trim_right_space(string(data)))
	defer delete(lines)
	defer delete(data)

	instructions1 := parse_instructions(lines)
	instructions2 := parse_instructions(lines)
	variables := collect_variables(instructions1)

	defer {
		for inst in instructions1 {
			delete(inst.coe)
		}
		for inst in instructions2 {
			delete(inst.coe)
		}
		delete(instructions1)
		delete(instructions2)
		delete(variables)
	}

	part1 := eliminate_for(&instructions1, variables, "SHOVEL")
	part2 := eliminate_for(&instructions2, variables, "X")

	fmt.println("Location of SHOVEL:", part1)
	fmt.println("Location of X:", part2)
}

