package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	a, b, c := shared.ReadTriple()

	for c > 0 && c%b != 0 {
		c -= a
	}
	if c >= 0 {
		fmt.Println("Yes")
	} else {
		fmt.Println("No")
	}
}
