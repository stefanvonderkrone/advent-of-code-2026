package main

import "../iterator"
import "core:fmt"
import "core:os"
import "core:strconv"
import "core:strings"

INPUT_TEST :: "input_test.txt"
INPUT_01 :: "input_01.txt"

Graph :: map[int][dynamic]int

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

	graph: Graph

	for {
		str, ok := iterator.iterator_read(&it, '\n')
		line := strings.trim_space(str)
		if len(line) > 0 {
			parse_line(&graph, line)
		}
		if !ok {
			break
		}
	}

	run_01(graph)
	when filename == INPUT_TEST {
		run_02(graph, {{1, {11, 20}}, {2, {10, 22}}, {3, {12, 20}}}, 7)
	} else {
		run_02(graph, {{1, {47, 30}}, {2, {29, 59}}, {3, {56, 35}}}, 2026)
	}
}

Point :: [2]int

Anchor :: struct {
	id:    int,
	point: Point,
}

// Corner c0 sits at (0, 0), corner a at (n-1, 0) and corner b at (0, n-1).
// A light at (x, y) has distance x + y to c0 and (n-1-x) + y to a.
grid_points :: proc(graph: Graph) -> map[int]Point {
	c0 := -1
	for id, neighbours in graph {
		if len(neighbours) == 2 {
			c0 = id
			break
		}
	}
	d0 := bfs(graph, c0)
	defer delete(d0)

	side := 0
	for id in graph {
		side = max(side, d0[id])
	}
	side = side / 2

	a := -1
	for id, neighbours in graph {
		if len(neighbours) == 2 && d0[id] == side {
			a = id
			break
		}
	}
	da := bfs(graph, a)
	defer delete(da)

	points := make(map[int]Point)
	for id in graph {
		x := (d0[id] - da[id] + side) / 2
		points[id] = {x, d0[id] - x}
	}
	return points
}

// the 8 rotations and flips of the grid
orient :: proc(p: Point, o: int) -> Point {
	q := p
	if o & 4 != 0 {
		q = {q.y, q.x}
	}
	if o & 1 != 0 {
		q.x = -q.x
	}
	if o & 2 != 0 {
		q.y = -q.y
	}
	return q
}

run_02 :: proc(graph: Graph, anchors: []Anchor, target: int) {
	points := grid_points(graph)
	defer delete(points)

	for o in 0 ..< 8 {
		offset := anchors[0].point - orient(points[anchors[0].id], o)
		fits := true
		for anchor in anchors[1:] {
			if orient(points[anchor.id], o) + offset != anchor.point {
				fits = false
			}
		}
		if fits {
			p := orient(points[target], o) + offset
			fmt.printfln("light %i: %i,%i", target, p.x, p.y)
		}
	}
}

parse_line :: proc(graph: ^Graph, line: string) {
	id_rest := strings.split(line, "-")
	id, _ := strconv.parse_int(id_rest[0])
	for other_str in strings.split(id_rest[1], ",") {
		other, _ := strconv.parse_int(other_str)
		connect(graph, id, other)
		connect(graph, other, id)
	}
}

connect :: proc(graph: ^Graph, a, b: int) {
	if a not_in graph {
		graph[a] = {}
	}
	append(&graph[a], b)
}

// The middle light has the same distance to all four corners.
// Corners are the only lights with two wires.
run_01 :: proc(graph: Graph) {
	corners: [dynamic]int
	for id, neighbours in graph {
		if len(neighbours) == 2 {
			append(&corners, id)
		}
	}
	fmt.printfln("lights: %i, corners: %v", len(graph), corners[:])

	distances: [4]map[int]int
	for corner, i in corners[:4] {
		distances[i] = bfs(graph, corner)
	}

	for id in graph {
		d := distances[0][id]
		if distances[1][id] == d && distances[2][id] == d && distances[3][id] == d {
			fmt.printfln("middle: %i", id)
		}
	}
}

bfs :: proc(graph: Graph, start: int) -> map[int]int {
	distance := make(map[int]int)
	distance[start] = 0
	queue: [dynamic]int
	append(&queue, start)
	for head := 0; head < len(queue); head += 1 {
		current := queue[head]
		for next in graph[current] {
			if next not_in distance {
				distance[next] = distance[current] + 1
				append(&queue, next)
			}
		}
	}
	return distance
}
