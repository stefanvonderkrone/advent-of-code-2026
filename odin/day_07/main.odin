package main

import "../iterator"
import "core:fmt"
import "core:os"
import "core:strconv"
import "core:strings"

INPUT_TEST :: "input_test.txt"
INPUT_01 :: "input_01.txt"

Point :: [2]int

Kind :: enum {
	At,
	Offset,
	Between,
}

Rule :: struct {
	kind:   Kind,
	point:  Point,
	a, b:   string,
}

Rules :: map[string]Rule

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

	rules: Rules
	// names can have more than one rule, part 2 needs all of them
	all_rules: [dynamic]Named_Rule

	for {
		str, ok := iterator.iterator_read(&it, '\n')
		line := strings.trim_space(str)
		if len(line) > 0 {
			name, rule := parse_rule(line)
			rules[name] = rule
			append(&all_rules, Named_Rule{name, rule})
		}
		if !ok {
			break
		}
	}

	run_01(rules)
	when filename == INPUT_01 {
		run_02(all_rules[:])
	}
}

Named_Rule :: struct {
	name: string,
	rule: Rule,
}

// X cannot be found by following rules one at a time.
// Each rule is a linear equation, so solve them all together
// with Gauss-Jordan elimination. Both axes share the coefficients.
run_02 :: proc(all_rules: []Named_Rule) {
	index: map[string]int
	defer delete(index)
	var :: proc(index: ^map[string]int, name: string) -> int {
		if name not_in index {
			index[name] = len(index)
		}
		return index[name]
	}
	for r in all_rules {
		var(&index, r.name)
		if r.rule.kind != .At {
			var(&index, r.rule.a)
		}
		if r.rule.kind == .Between {
			var(&index, r.rule.b)
		}
	}

	cols := len(index) + 2
	rx := len(index)
	ry := len(index) + 1
	m := make([][]f64, len(all_rules))
	for r, i in all_rules {
		row := make([]f64, cols)
		z := index[r.name]
		switch r.rule.kind {
		case .At:
			row[z] = 1
			row[rx] = f64(r.rule.point.x)
			row[ry] = f64(r.rule.point.y)
		case .Offset:
			row[z] += 1
			row[index[r.rule.a]] -= 1
			row[rx] = f64(r.rule.point.x)
			row[ry] = f64(r.rule.point.y)
		case .Between:
			row[z] += 2
			row[index[r.rule.a]] -= 1
			row[index[r.rule.b]] -= 1
		}
		m[i] = row
	}

	EPS :: 1e-9
	pivot_row := make([]int, len(index))
	defer delete(pivot_row)
	for &p in pivot_row {
		p = -1
	}

	rank := 0
	for c in 0 ..< len(index) {
		best := rank
		for r in rank ..< len(m) {
			if abs(m[r][c]) > abs(m[best][c]) {
				best = r
			}
		}
		if best >= len(m) || abs(m[best][c]) < EPS {
			continue
		}
		m[rank], m[best] = m[best], m[rank]
		f := m[rank][c]
		for k in 0 ..< cols {
			m[rank][k] /= f
		}
		for r in 0 ..< len(m) {
			g := m[r][c]
			if r == rank || abs(g) < EPS {
				continue
			}
			for k in 0 ..< cols {
				m[r][k] -= g * m[rank][k]
			}
		}
		pivot_row[c] = rank
		rank += 1
	}

	x := index["X"]
	r := pivot_row[x]
	if r < 0 {
		fmt.println("X is not determined")
		return
	}
	for k in 0 ..< len(index) {
		if k != x && abs(m[r][k]) > EPS {
			fmt.println("X is not determined")
			return
		}
	}
	fmt.printfln("X: %.0f,%.0f (rank %i)", m[r][rx], m[r][ry], rank)
}

parse_point :: proc(str: string) -> Point {
	coords := strings.split(str, ",")
	x, _ := strconv.parse_int(coords[0])
	y, _ := strconv.parse_int(coords[1])
	return {x, y}
}

parse_rule :: proc(line: string) -> (string, Rule) {
	words := strings.split(line, " ")
	name := words[0]
	switch {
	case words[2] == "at":
		return name, Rule{kind = .At, point = parse_point(words[3])}
	case words[2] == "between":
		return name, Rule{kind = .Between, a = words[3], b = words[5]}
	case:
		return name, Rule{kind = .Offset, point = parse_point(words[2]), a = words[4]}
	}
}

run_01 :: proc(rules: Rules) {
	known: map[string]Point
	defer delete(known)
	p := locate(rules, &known, "SHOVEL")
	fmt.printfln("SHOVEL: %i,%i", p.x, p.y)
}

locate :: proc(rules: Rules, known: ^map[string]Point, name: string) -> Point {
	if p, ok := known[name]; ok {
		return p
	}
	rule := rules[name]
	p: Point
	switch rule.kind {
	case .At:
		p = rule.point
	case .Offset:
		p = locate(rules, known, rule.a) + rule.point
	case .Between:
		sum := locate(rules, known, rule.a) + locate(rules, known, rule.b)
		if sum.x % 2 != 0 || sum.y % 2 != 0 {
			fmt.eprintfln("%s is not on a whole coordinate", name)
		}
		p = sum / 2
	}
	known[name] = p
	return p
}
