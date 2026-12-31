package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	left := shared.ReadInt()
	plastic := shared.ReadInt()
	glass := shared.ReadInt()
	spent := glass - shared.ReadInt()
	liters := 0

	if spent <= plastic && left >= glass {
		liters = (left-glass)/spent + 1
		left -= liters * spent
	}

	fmt.Println(liters + left/plastic)
}
