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
	size := shared.ReadInt() - 1
	roots := 0

	for number := 1; number <= size; number++ {
		if common(number, size) == 1 {
			roots++
		}
	}

	fmt.Println(roots)
}
