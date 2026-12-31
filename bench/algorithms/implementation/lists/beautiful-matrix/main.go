package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	for row := range 5 {
		place := slices.Index(shared.ReadInts(), 1)

		if place >= 0 {
			fmt.Println(shared.Abs(row-2) + shared.Abs(place-2))
		}
	}
}
