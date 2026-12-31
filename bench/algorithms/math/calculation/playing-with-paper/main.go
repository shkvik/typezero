package main

import (
	"algorithms/shared"
	"fmt"
)

func ships(a, b int) int {
	if b == 0 {
		return 0
	}

	return a/b + ships(b, a%b)
}

func main() {
	fmt.Println(ships(shared.ReadPair()))
}
