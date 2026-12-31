package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	product := shared.ReadInt() - 1

	for x := 1; x*x < product; x++ {
		rest := product/x - x - 1

		if product%x == 0 && rest > 0 && rest%2 == 0 {
			fmt.Println(x, rest/2)

			return
		}
	}

	fmt.Println("NO")
}
