package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	cards := shared.ReadInt()
	heights := 0

	for floors := 1; floors*(3*floors+1)/2 <= cards; floors++ {
		if (cards+floors)%3 == 0 {
			heights++
		}
	}

	fmt.Println(heights)
}
