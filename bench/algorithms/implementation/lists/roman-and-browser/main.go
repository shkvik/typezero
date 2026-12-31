package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	_, step := shared.ReadPair()
	tabs := shared.ReadInts()
	most := 0

	for start := range step {
		sum := 0

		for index, tab := range tabs {
			if index%step != start {
				sum += tab
			}
		}

		most = max(most, shared.Abs(sum))
	}

	fmt.Println(most)
}
