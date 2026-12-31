package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	a1, b1, c1 := shared.ReadTriple()
	a2, b2, c2 := shared.ReadTriple()
	isAll1, isAll2 := a1 == 0 && b1 == 0, a2 == 0 && b2 == 0

	switch {
	case isAll1 && c1 != 0 || isAll2 && c2 != 0:
		fmt.Println(0)
	case isAll1 || isAll2:
		fmt.Println(-1)
	case a1*b2 != a2*b1:
		fmt.Println(1)
	case a1*c2 == a2*c1 && b1*c2 == b2*c1:
		fmt.Println(-1)
	default:
		fmt.Println(0)
	}
}
