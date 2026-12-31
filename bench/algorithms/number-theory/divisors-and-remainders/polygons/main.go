package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	most, polygons := shared.ReadPair()

	if polygons == 1 {
		fmt.Println(3)

		return
	}

	totient := make([]int, most+1)

	for number := range totient {
		totient[number] = number
	}

	for number := 2; number <= most; number++ {
		if totient[number] != number {
			continue
		}

		for other := number; other <= most; other += number {
			totient[other] -= totient[other] / number
		}
	}

	chosen := totient[3:]
	slices.Sort(chosen)
	fmt.Println(2 + shared.Sum(chosen[:polygons]))
}
