package main

import (
	"algorithms/shared"
	"fmt"
)

func starts(size, jump int) int {
	last := size - 1

	return (last%jump + 1) * (last/jump + 1)
}

func main() {
	length, width, jump := shared.ReadTriple()
	fmt.Println(starts(length, jump) * starts(width, jump))
}
