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
	first, second := shared.ReadPair()

	if common(first, second) != 1 {
		fmt.Println("Impossible")

		return
	}

	for first != second {
		if first > second {
			count := (first - 1) / second
			fmt.Print(count, "A")
			first -= count * second
		} else {
			count := (second - 1) / first
			fmt.Print(count, "B")
			second -= count * first
		}
	}

	fmt.Println()
}
