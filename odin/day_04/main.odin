package main

import "../iterator"
import "core:fmt"
import "core:os"
import "core:strings"

INPUT_TEST :: "input_test.txt"
INPUT_TEST_02 :: "input_test_02.txt"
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

	barcodes: [dynamic]string
	defer delete(barcodes)

	for {
		str, ok := iterator.iterator_read(&it, '\n')
		line := strings.trim_space(str)
		if len(line) > 0 {
			append(&barcodes, line)
		}
		if !ok {
			break
		}
	}

	run_01(barcodes[:])
	run_02(barcodes[:])
}

run_02 :: proc(barcodes: []string) {
	barcode := strings.concatenate(barcodes)
	defer delete(barcode)
	fmt.printfln("joined: %i", min_period(barcode))
}

run_01 :: proc(barcodes: []string) {
	total := 0
	for barcode in barcodes {
		total += min_period(barcode)
	}
	fmt.printfln("total: %i", total)
}

min_period :: proc(barcode: string) -> int {
	for period in 1 ..< len(barcode) {
		if fits_period(barcode, period) {
			return period
		}
	}
	return len(barcode)
}

fits_period :: proc(barcode: string, period: int) -> bool {
	for start in 0 ..< period {
		color: u8 = '?'
		for i := start; i < len(barcode); i += period {
			c := barcode[i]
			if c == '?' {
				continue
			}
			if color == '?' {
				color = c
			} else if c != color {
				return false
			}
		}
	}
	return true
}
