package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	_, period := shared.ReadPair()
	values := shared.ReadInts()
	changes := 0

	for start := range period {
		ones, twos := 0, 0

		for index := start; index < len(values); index += period {
			if values[index] == 1 {
				ones++
			} else {
				twos++
			}
		}

		changes += min(ones, twos)
	}

	fmt.Println(changes)
}
