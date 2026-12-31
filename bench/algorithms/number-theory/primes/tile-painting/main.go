package main

import (
	"algorithms/shared"
	"fmt"
)

func colors(length int) int {
	for factor := 2; factor*factor <= length; factor++ {
		if length%factor != 0 {
			continue
		}

		rest := length

		for rest%factor == 0 {
			rest /= factor
		}
		if rest == 1 {
			return factor
		}

		return 1
	}

	return length
}

func main() {
	fmt.Println(colors(shared.ReadInt()))
}
