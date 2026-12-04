package main

import "../iterator"
import "core:fmt"
import "core:os"
import "core:strings"

INPUT_TEST :: "input_test.txt"
INPUT_01 :: "input_01.txt"

Grid :: [dynamic]string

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

	// test input holds several maps, separated by blank lines
	grids: [dynamic]Grid
	grid: Grid

	for {
		str, ok := iterator.iterator_read(&it, '\n')
		line := strings.trim_space(str)
		if len(line) > 0 {
			append(&grid, line)
		} else if len(grid) > 0 {
			append(&grids, grid)
			grid = {}
		}
		if !ok {
			break
		}
	}
	if len(grid) > 0 {
		append(&grids, grid)
	}

	run_01(grids[:])
	run_02(grids[:])
}

run_01 :: proc(grids: []Grid) {
	for grid in grids {
		fmt.printfln("squares: %i", count_squares(grid[:]))
	}
}

run_02 :: proc(grids: []Grid) {
	for grid in grids {
		fmt.printfln("rotated squares: %i", count_rotated_squares(grid[:]))
	}
}

Point :: [2]int

is_tree :: proc(grid: []string, p: Point) -> bool {
	return p.y >= 0 && p.y < len(grid) && p.x >= 0 && p.x < len(grid[0]) && grid[p.y][p.x] == '#'
}

// Every square has exactly one edge with dx > 0 and dy >= 0,
// so walking only those edges counts each square once.
count_rotated_squares :: proc(grid: []string) -> int {
	trees: [dynamic]Point
	defer delete(trees)
	for row, y in grid {
		for x in 0 ..< len(row) {
			if row[x] == '#' {
				append(&trees, Point{x, y})
			}
		}
	}

	total := 0
	for p in trees {
		for q in trees {
			d := q - p
			if d.x <= 0 || d.y < 0 {
				continue
			}
			n := Point{-d.y, d.x}
			if is_tree(grid, q + n) && is_tree(grid, p + n) {
				total += 1
			}
		}
	}
	return total
}

count_squares :: proc(grid: []string) -> int {
	rows := len(grid)
	cols := len(grid[0])
	total := 0
	for r in 0 ..< rows {
		for c in 0 ..< cols {
			if grid[r][c] != '#' {
				continue
			}
			for k := 1; r + k < rows && c + k < cols; k += 1 {
				if grid[r][c + k] == '#' && grid[r + k][c] == '#' && grid[r + k][c + k] == '#' {
					total += 1
				}
			}
		}
	}
	return total
}
