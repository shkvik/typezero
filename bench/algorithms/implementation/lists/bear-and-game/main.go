package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	shared.ReadInt()
	last := 0

	for _, minute := range shared.ReadInts() {
		if minute-last > 15 {
			break
		}

		last = minute
	}

	fmt.Println(min(90, last+15))
}
