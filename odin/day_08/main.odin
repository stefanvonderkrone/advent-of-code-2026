package main

import "core:fmt"
import "core:math"
import "core:os"
import "core:strconv"
import "core:strings"

INPUT_TEST :: "input_test.txt"
INPUT_01 :: "input_01.txt"

Params :: struct {
	seed:   string,
	start:  int,
	length: int,
}

main :: proc() {
	filename :: INPUT_01
	data, err := os.read_entire_file(filename, context.allocator)
	if err != nil {
		fmt.eprintln(err)
		return
	}
	defer delete(data)

	params: Params
	for line in strings.split_lines(string(data)) {
		parts := strings.split(line, ": ")
		if len(parts) != 2 {
			continue
		}
		switch parts[0] {
		case "Seed":
			params.seed = parts[1]
		case "Password start":
			params.start, _ = strconv.parse_int(parts[1])
		case "Password length":
			params.length, _ = strconv.parse_int(parts[1])
		}
	}

	run_01(params)
	run_02(params)
}

run_01 :: proc(params: Params) {
	end := params.start - 1 + params.length
	text: [dynamic]u8
	defer delete(text)
	append(&text, params.seed)

	for n := 1; len(text) < end; n += 1 {
		for i := 2 * n - 2; i >= n - 1; i -= 1 {
			append(&text, text[i])
		}
	}

	fmt.printfln("password: %s", string(text[params.start - 1:end]))
}

OFFSET :: 100000000000000

run_02 :: proc(params: Params) {
	password := make([]u8, params.length)
	defer delete(password)
	for i in 0 ..< params.length {
		password[i] = letter_at(params.seed, params.start - 1 + OFFSET + i)
	}
	fmt.printfln("password: %s", string(password))
}

// After step n the string has seed + n(n+1)/2 letters.
// A letter that step n added is a copy of an earlier letter,
// so follow the copies back until the position is in the seed.
letter_at :: proc(seed: string, position: int) -> u8 {
	s := len(seed)
	p := position
	for p >= s {
		n := int(math.sqrt(f64(2 * (p - s))))
		for s + n * (n + 1) / 2 <= p {
			n += 1
		}
		for n > 1 && s + (n - 1) * n / 2 > p {
			n -= 1
		}
		k := p - (s + (n - 1) * n / 2)
		p = 2 * n - 2 - k
	}
	return seed[p]
}
