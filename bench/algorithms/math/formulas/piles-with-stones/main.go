package main

import (
	"algorithms/shared"
	"fmt"
)

func total() int {
	sum := 0

	for _, stones := range shared.ReadInts() {
		sum += stones
	}

	return sum
}

func main() {
	shared.ReadInt()
	before := total()

	if before >= total() {
		fmt.Println("Yes")
	} else {
		fmt.Println("No")
	}
}
