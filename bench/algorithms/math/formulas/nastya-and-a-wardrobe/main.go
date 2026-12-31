package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func main() {
	dresses, months := shared.ReadPair()

	if dresses == 0 {
		fmt.Println(0)

		return
	}

	start := (2*(dresses%modulo) - 1 + modulo) % modulo
	fmt.Println((start*shared.Power(2, months, modulo) + 1) % modulo)
}
