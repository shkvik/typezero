package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	count := shared.ReadInt()
	piles := shared.ReadInts()
	smallest, same := slices.Min(piles), 0

	for _, pile := range piles {
		if pile == smallest {
			same++
		}
	}
	if same > count/2 {
		fmt.Println("Bob")
	} else {
		fmt.Println("Alice")
	}
}
