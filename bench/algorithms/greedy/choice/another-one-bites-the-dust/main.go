package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	a, b, both := shared.ReadTriple()
	length := 2*min(a, b) + 2*both

	if a != b {
		length++
	}

	fmt.Println(length)
}
