package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	shared.ReadInt()
	a1, a2, a3 := shared.ReadTriple()
	b1, b2, b3 := shared.ReadTriple()
	least := max(0, a1-b1-b3, a2-b2-b1, a3-b3-b2)
	most := min(a1, b2) + min(a2, b3) + min(a3, b1)
	fmt.Println(least, most)
}
