package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	size := shared.ReadInt()

	if size%2 == 1 {
		fmt.Println(-1)

		return
	}

	for pair := 1; pair <= size/2; pair++ {
		fmt.Print(2*pair, " ", 2*pair-1, " ")
	}
}
