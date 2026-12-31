package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	shared.ReadInt()
	last, ways := -1, 0

	for index, nut := range shared.ReadInts() {
		if nut == 0 {
			continue
		}
		if last < 0 {
			ways = 1
		} else {
			ways *= index - last
		}

		last = index
	}

	fmt.Println(ways)
}
