package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	ones := shared.ReadInt()
	side := 1

	for (side*side+1)/2 < ones || ones == 3 && side < 5 {
		side += 2
	}

	fmt.Println(side)
}
