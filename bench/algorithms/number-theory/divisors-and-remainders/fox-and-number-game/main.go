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
	count := shared.ReadInt()
	divisor := 0

	for _, own := range shared.ReadInts() {
		divisor = common(divisor, own)
	}

	fmt.Println(count * divisor)
}
