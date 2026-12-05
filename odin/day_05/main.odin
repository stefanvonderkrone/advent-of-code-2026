package main

import "core:fmt"
import "core:os"
import "core:strconv"
import "core:strings"

INPUT_TEST :: "input_test.txt"
INPUT_01 :: "input_01.txt"

Kind :: enum {
	Append,
	Multiply,
	Divide,
	Replace,
	Oct,
	Backspace,
}

Button :: struct {
	kind: Kind,
	a, b: string,
	n:    int,
}

main :: proc() {
	filename :: INPUT_01
	data, err := os.read_entire_file(filename, context.allocator)
	if err != nil {
		fmt.eprintln(err)
		return
	}
	defer delete(data)

	buttons := parse_buttons(string(data))
	defer delete(buttons)

	run_01(buttons[:])
	run_02(buttons[:])
}

parse_buttons :: proc(input: string) -> [dynamic]Button {
	buttons: [dynamic]Button
	for field in strings.fields(input) {
		label := strings.trim(field, "[]")
		switch {
		case label == "oct":
			append(&buttons, Button{kind = .Oct})
		case label == "bksp":
			append(&buttons, Button{kind = .Backspace})
		case strings.contains(label, "->"):
			parts := strings.split(label, "->")
			append(&buttons, Button{kind = .Replace, a = parts[0], b = parts[1]})
		case label[0] == '*':
			n, _ := strconv.parse_int(label[1:])
			append(&buttons, Button{kind = .Multiply, n = n})
		case label[0] == '/':
			n, _ := strconv.parse_int(label[1:])
			append(&buttons, Button{kind = .Divide, n = n})
		case:
			append(&buttons, Button{kind = .Append, a = label})
		}
	}
	return buttons
}

run_01 :: proc(buttons: []Button) {
	reachable := reach(buttons, presses = 3)
	defer delete(reachable)
	print_sum(reachable)
}

MAX_DISPLAY :: 9999

run_02 :: proc(buttons: []Button) {
	reachable := reach(buttons, max_value = MAX_DISPLAY)
	defer delete(reachable)
	print_sum(reachable)
}

print_sum :: proc(reachable: map[int]struct{}) {
	sum := 0
	for value in reachable {
		sum += value
	}
	fmt.printfln("reachable: %i, sum: %i", len(reachable), sum)
}

// presses < 0 means no press limit, max_value < 0 means no display limit
reach :: proc(buttons: []Button, presses := -1, max_value := -1) -> map[int]struct{} {
	seen := make(map[int]struct{})
	seen[0] = {}
	frontier: [dynamic]int
	append(&frontier, 0)
	defer delete(frontier)

	for step := 0; len(frontier) > 0 && (presses < 0 || step < presses); step += 1 {
		next: [dynamic]int
		for value in frontier {
			for button in buttons {
				result := press(button, value)
				if max_value >= 0 && result > max_value {
					continue
				}
				if result not_in seen {
					seen[result] = {}
					append(&next, result)
				}
			}
		}
		delete(frontier)
		frontier = next
	}
	return seen
}

press :: proc(button: Button, value: int) -> int {
	buf: [32]u8
	switch button.kind {
	case .Append:
		digits := value == 0 ? "" : strconv.write_int(buf[:], i64(value), 10)
		joined := strings.concatenate({digits, button.a}, context.temp_allocator)
		result, _ := strconv.parse_int(joined)
		return result
	case .Multiply:
		return value * button.n
	case .Divide:
		return value / button.n
	case .Replace:
		digits := strconv.write_int(buf[:], i64(value), 10)
		replaced, _ := strings.replace_all(digits, button.a, button.b, context.temp_allocator)
		result, _ := strconv.parse_int(replaced)
		return result
	case .Oct:
		digits := strconv.write_int(buf[:], i64(value), 8)
		result, _ := strconv.parse_int(digits, 10)
		return result
	case .Backspace:
		return value / 10
	}
	return value
}
