package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	rest, under, wanted := shared.ReadTriple()

	for place := 1; place <= under; place++ {
		if rest*10/under == wanted {
			fmt.Println(place)

			return
		}

		rest = rest * 10 % under
	}

	fmt.Println(-1)
}
