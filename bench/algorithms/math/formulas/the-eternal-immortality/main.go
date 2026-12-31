package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	a, b := shared.ReadPair()
	digit := 1

	for factor := a + 1; factor <= min(b, a+10); factor++ {
		digit = digit * (factor % 10) % 10
	}

	fmt.Println(digit)
}
