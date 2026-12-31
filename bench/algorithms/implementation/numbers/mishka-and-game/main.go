package main

import (
	"algorithms/shared"
	"cmp"
	"fmt"
)

func main() {
	balance := 0

	for range shared.ReadInt() {
		balance += cmp.Compare(shared.ReadPair())
	}

	switch {
	case balance == 0:
		fmt.Println("Friendship is magic!^^")
	case balance > 0:
		fmt.Println("Mishka")
	default:
		fmt.Println("Chris")
	}
}
