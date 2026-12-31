package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	points, misha, vanya := shared.ReadTriple()
	first := misha / points
	second := vanya / points

	if first == 0 && vanya%points != 0 || second == 0 && misha%points != 0 {
		fmt.Println(-1)
	} else {
		fmt.Println(first + second)
	}
}
