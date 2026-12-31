package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	upper, lower := 0, 0
	hasMixed := false

	for range shared.ReadInt() {
		x, y := shared.ReadPair()
		upper += x
		lower += y
		hasMixed = hasMixed || (x+y)%2 == 1
	}

	switch {
	case upper%2 == 0 && lower%2 == 0:
		fmt.Println(0)
	case upper%2 == lower%2 && hasMixed:
		fmt.Println(1)
	default:
		fmt.Println(-1)
	}
}
