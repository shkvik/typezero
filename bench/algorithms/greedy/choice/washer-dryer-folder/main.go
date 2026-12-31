package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	numbers := shared.ReadInts()
	pieces, machines, times := numbers[0], numbers[1:4], numbers[4:7]
	starts := make([]int, pieces)

	for index := range starts {
		for kind, count := range machines {
			if index >= count {
				starts[index] = max(starts[index], starts[index-count]+times[kind])
			}
		}
	}

	fmt.Println(starts[pieces-1] + shared.Sum(times))
}
