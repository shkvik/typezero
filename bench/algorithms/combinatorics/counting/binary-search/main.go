package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func main() {
	size, value, place := shared.ReadTriple()
	less, greater := value-1, size-value
	ways := 1
	left, right := 0, size

	for left < right {
		middle := (left + right) / 2

		switch {
		case middle > place:
			ways = ways * max(0, greater) % modulo
			greater--
			right = middle
			continue
		case middle < place:
			ways = ways * max(0, less) % modulo
			less--
		}

		left = middle + 1
	}

	for count := 1; count <= less+greater; count++ {
		ways = ways * count % modulo
	}

	fmt.Println(ways)
}
