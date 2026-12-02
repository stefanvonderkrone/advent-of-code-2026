package main

import "../iterator"
import "core:fmt"
import "core:os"
import "core:strings"

INPUT_TEST :: "input_test.txt"
INPUT_01 :: "input_01.txt"

COLORS :: "roygbv"

main :: proc() {
	filename :: INPUT_01
	file_handle, err_handle := os.open(filename)
	if err_handle != nil {
		fmt.eprintln(err_handle)
		return
	}
	defer os.close(file_handle)

	stream := os.to_stream(file_handle)
	it: iterator.Iterator
	iterator.iterator_init(&it, &stream)

	programs: [dynamic]string
	defer delete(programs)

	for {
		str, ok := iterator.iterator_read(&it, '\n')
		line := strings.trim_space(str)
		if len(line) > 0 {
			append(&programs, line)
		}
		if !ok {
			break
		}
	}

	run_01(programs[:])
	run_02(programs[:])
}

run_01 :: proc(programs: []string) {
	for program in programs {
		fmt.printfln("distance: %i", distance(program))
	}
}

run_02 :: proc(programs: []string) {
	for program in programs {
		fmt.printfln("rearranged distance: %i", rearranged_distance(program))
	}
}

rearranged_distance :: proc(program: string) -> int {
	counts: [6]int
	for c in program {
		counts[strings.index_rune(COLORS, c)] += 1
	}

	position := 0
	total := 0
	for _ in program {
		for k in 0 ..< 6 {
			target := (position - k + 6) % 6
			if counts[target] > 0 {
				counts[target] -= 1
				total += 6 - k
				position = target
				break
			}
		}
	}
	return total
}

distance :: proc(program: string) -> int {
	position := 0
	total := 0
	for c in program {
		target := strings.index_rune(COLORS, c)
		step := (target - position + 5) % 6 + 1
		total += step
		position = target
	}
	return total
}
