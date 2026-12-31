package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	coin := shared.ReadInt()
	fmt.Print(coin)

	for coin > 1 {
		factor := 2

		for coin%factor != 0 {
			factor++
		}

		coin /= factor
		fmt.Print(" ", coin)
	}

	fmt.Println()
}
