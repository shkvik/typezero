package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	shared.ReadInt()
	values := append(shared.ReadInts(), 1001)
	longest, run, last := 0, 1, 0

	for _, value := range values {
		if value == last+1 {
			run++
		} else {
			run = 1
		}

		longest = max(longest, run-2)
		last = value
	}

	fmt.Println(longest)
}
