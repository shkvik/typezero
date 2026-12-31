package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	first := shared.ReadInt()
	second := shared.ReadInt()
	most1 := shared.ReadInt()
	most2 := shared.ReadInt()
	cards := shared.ReadInt()
	free := first*(most1-1) + second*(most2-1)

	if most1 > most2 {
		first, second = second, first
		most1, most2 = most2, most1
	}

	one := min(first, cards/most1)
	other := min(second, (cards-one*most1)/most2)
	fmt.Println(max(0, cards-free), one+other)
}
