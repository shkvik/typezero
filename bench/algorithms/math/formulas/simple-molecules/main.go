package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	a, b, c := shared.ReadTriple()
	bonds := []int{a + b - c, b + c - a, a + c - b}

	if slices.Min(bonds) < 0 || bonds[0]%2 != 0 {
		fmt.Println("Impossible")
	} else {
		fmt.Println(bonds[0]/2, bonds[1]/2, bonds[2]/2)
	}
}
