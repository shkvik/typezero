package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	x, y, z := shared.ReadTriple()
	green, purple, black := shared.ReadTriple()

	if green >= x && green-x+purple >= y && green+purple+black >= x+y+z {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
