package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func main() {
	years := shared.ReadInt()

	if years == 0 {
		fmt.Println(1)

		return
	}

	half := shared.Power(2, years-1, modulo)
	fmt.Println(half * ((2*half + 1) % modulo) % modulo)
}
