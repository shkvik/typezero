package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	size, parts := shared.ReadPair()
	counts := make([]int, parts)

	for number := 1; number <= parts; number++ {
		own := size / parts

		if number <= size%parts {
			own++
		}

		counts[number*number%parts] += own
	}

	pairs := 0

	for rest, count := range counts {
		pairs += count * counts[(parts-rest)%parts]
	}

	fmt.Println(pairs)
}
