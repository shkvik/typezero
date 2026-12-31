package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	size, row, column := shared.ReadTriple()
	middle := []int{size / 2, size/2 + 1}

	if slices.Contains(middle, row) && slices.Contains(middle, column) {
		fmt.Println("NO")
	} else {
		fmt.Println("YES")
	}
}
