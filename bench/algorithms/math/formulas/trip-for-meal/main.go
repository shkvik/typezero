package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	visits := shared.ReadInt()
	a := shared.ReadInt()
	b := shared.ReadInt()
	c := shared.ReadInt()

	if visits == 1 {
		fmt.Println(0)
	} else {
		fmt.Println(min(a, b) + (visits-2)*min(a, b, c))
	}
}
