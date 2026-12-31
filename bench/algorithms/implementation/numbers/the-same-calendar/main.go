package main

import (
	"algorithms/shared"
	"fmt"
)

func isLeap(year int) bool {
	return year%400 == 0 || year%4 == 0 && year%100 != 0
}

func main() {
	start := shared.ReadInt()
	year, shift := start, 0

	for year == start || shift != 0 || isLeap(year) != isLeap(start) {
		if isLeap(year) {
			shift++
		}

		shift = (shift + 1) % 7
		year++
	}

	fmt.Println(year)
}
