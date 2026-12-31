package main

import (
	"algorithms/shared"
	"fmt"
)

func choose(all, taken int) int {
	if taken > all {
		return 0
	}

	ways := 1

	for index := 1; index <= taken; index++ {
		ways = ways * (all - taken + index) / index
	}

	return ways
}

func main() {
	boys, girls, actors := shared.ReadTriple()
	total := 0

	for count := 4; count < actors; count++ {
		total += choose(boys, count) * choose(girls, actors-count)
	}

	fmt.Println(total)
}
