package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	left := shared.ReadInt()
	divisor := shared.ReadInt()
	step := shared.ReadInt()
	split := shared.ReadInt()
	spent := 0

	for left > 1 {
		if divisor == 1 || left < divisor {
			spent += (left - 1) * step
			break
		}

		rest, next := left%divisor, left/divisor
		spent += rest*step + min(split, (left-rest-next)*step)
		left = next
	}

	fmt.Println(spent)
}
