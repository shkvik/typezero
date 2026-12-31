package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	left := shared.ReadInt()
	lovely := 1

	for factor := 2; factor*factor <= left; factor++ {
		if left%factor == 0 {
			lovely *= factor
		}

		for left%factor == 0 {
			left /= factor
		}
	}

	fmt.Println(lovely * left)
}
