package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	x1, y1, z1 := shared.ReadTriple()
	x2, y2, z2 := shared.ReadTriple()

	if x1 == x2 || y1 == y2 || z1 == z2 {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
