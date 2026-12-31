package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	size := shared.ReadInt()
	x, y := shared.ReadPair()

	if max(x, y)-1 <= size-min(x, y) {
		fmt.Println("White")
	} else {
		fmt.Println("Black")
	}
}
