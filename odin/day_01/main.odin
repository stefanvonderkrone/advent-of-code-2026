package main

import "../iterator"
import "core:fmt"
import "core:os"
import "core:slice"
import "core:strconv"
import "core:strings"

INPUT_TEST :: "input_test.txt"
INPUT_01 :: "input_01.txt"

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

	ids: [dynamic]int
	defer delete(ids)

	for {
		str, ok := iterator.iterator_read(&it, '\n')
		line := strings.trim_space(str)
		if len(line) > 0 {
			id, _ := strconv.parse_int(line)
			append(&ids, id)
		}
		if !ok {
			break
		}
	}

	run_01(ids[:])
	run_02(ids[:])
}

Count :: struct {
	id, count: int,
}

run_01 :: proc(ids: []int) {
	entries := count_ids(ids)
	defer delete(entries)

	slice.sort_by(entries[:], proc(a, b: Count) -> bool {
		return a.count > b.count
	})

	print_product(entries[:3])
}

run_02 :: proc(ids: []int) {
	entries := count_ids(ids)
	defer delete(entries)

	slice.sort_by(entries[:], proc(a, b: Count) -> bool {
		return a.count < b.count
	})

	print_product(entries[:3])
}

print_product :: proc(entries: []Count) {
	product := 1
	for e in entries {
		fmt.printfln("id: %i, count: %i", e.id, e.count)
		product *= e.id
	}

	fmt.printfln("product: %i", product)
}

count_ids :: proc(ids: []int) -> [dynamic]Count {
	counts := make(map[int]int)
	defer delete(counts)
	for id in ids {
		counts[id] += 1
	}

	entries: [dynamic]Count
	for id, count in counts {
		append(&entries, Count{id, count})
	}
	return entries
}
