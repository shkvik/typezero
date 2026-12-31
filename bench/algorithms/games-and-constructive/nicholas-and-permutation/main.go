package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	size := shared.ReadInt()
	numbers := shared.ReadInts()
	first, last := slices.Index(numbers, 1), slices.Index(numbers, size)
	fmt.Println(max(first, last, size-1-first, size-1-last))
}
