package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	a, b := shared.ReadPair()
	c, d := shared.ReadPair()

	for range 1000 {
		switch {
		case b < d:
			b += a
		case d < b:
			d += c
		default:
			fmt.Println(b)

			return
		}
	}

	fmt.Println(-1)
}
