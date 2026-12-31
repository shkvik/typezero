package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	count, place := shared.ReadPair()
	odd := (count + 1) / 2

	if place <= odd {
		fmt.Println(2*place - 1)
	} else {
		fmt.Println(2 * (place - odd))
	}
}
