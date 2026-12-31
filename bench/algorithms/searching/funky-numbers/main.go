package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	number := shared.ReadInt()
	triangular := map[int]bool{}

	for row := 1; row*(row+1)/2 < number; row++ {
		triangular[row*(row+1)/2] = true
	}

	isFunky := false

	for one := range triangular {
		isFunky = isFunky || triangular[number-one]
	}
	if isFunky {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
