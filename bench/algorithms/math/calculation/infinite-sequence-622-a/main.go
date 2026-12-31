package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	place := shared.ReadInt()

	for row := 1; place > row; row++ {
		place -= row
	}

	fmt.Println(place)
}
