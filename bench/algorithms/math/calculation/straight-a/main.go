package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	count, best := shared.ReadPair()
	sum := 0

	for _, mark := range shared.ReadInts() {
		sum += mark
	}

	more := 0

	for 2*(sum+more*best) < (2*best-1)*(count+more) {
		more++
	}

	fmt.Println(more)
}
