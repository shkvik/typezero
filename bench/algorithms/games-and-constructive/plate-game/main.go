package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	length, width, radius := shared.ReadTriple()

	if min(length, width) >= 2*radius {
		fmt.Println("First")
	} else {
		fmt.Println("Second")
	}
}
