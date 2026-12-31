package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	first, second := shared.ReadPair()
	pairs := 0

	for a := 0; a*a <= first; a++ {
		b := first - a*a

		if a+b*b == second {
			pairs++
		}
	}

	fmt.Println(pairs)
}
