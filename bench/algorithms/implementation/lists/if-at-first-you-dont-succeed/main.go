package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	numbers := shared.ReadInts()
	first, second, both, group := numbers[0], numbers[1], numbers[2], numbers[3]
	passed := first + second - both

	if both <= min(first, second) && passed < group {
		fmt.Println(group - passed)
	} else {
		fmt.Println(-1)
	}
}
