package main

import (
	"algorithms/shared"
	"fmt"
)

func resistors(a, b int) int {
	if b == 0 {
		return 0
	}

	return a/b + resistors(b, a%b)
}

func main() {
	fmt.Println(resistors(shared.ReadPair()))
}
