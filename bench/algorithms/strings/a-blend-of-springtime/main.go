package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func main() {
	cells := shared.ReadText()
	isPossible := false

	for _, order := range []string{"ABC", "ACB", "BAC", "BCA", "CAB", "CBA"} {
		isPossible = isPossible || strings.Contains(cells, order)
	}
	if isPossible {
		fmt.Println("Yes")
	} else {
		fmt.Println("No")
	}
}
