package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	shared.ReadInt()
	stones := 0

	for _, sign := range shared.ReadText() {
		if sign == '+' {
			stones++
		} else {
			stones = max(0, stones-1)
		}
	}

	fmt.Println(stones)
}
