package main

import (
	"algorithms/shared"
	"fmt"
)

func common(a, b int) int {
	if b == 0 {
		return a
	}

	return common(b, a%b)
}

func main() {
	sum := shared.ReadInt()
	over := (sum - 1) / 2

	for common(over, sum-over) != 1 {
		over--
	}

	fmt.Println(over, sum-over)
}
