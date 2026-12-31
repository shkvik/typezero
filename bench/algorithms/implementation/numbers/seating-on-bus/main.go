package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	rows, people := shared.ReadPair()

	for seat := 1; seat <= 2*rows; seat++ {
		if seat+2*rows <= people {
			fmt.Print(seat+2*rows, " ")
		}
		if seat <= people {
			fmt.Print(seat, " ")
		}
	}
}
