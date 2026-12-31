package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	size := shared.ReadInt()

	if size == 0 {
		fmt.Println(1)
	} else {
		fmt.Println(shared.Power(3, size-1, 1_000_003))
	}
}
