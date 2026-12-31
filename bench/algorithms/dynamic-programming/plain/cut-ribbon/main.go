package main

import (
	"algorithms/shared"
	"fmt"
	"math"
)

func main() {
	numbers := shared.ReadInts()
	most := []int{0}

	for place := 1; place <= numbers[0]; place++ {
		own := math.MinInt / 2

		for _, piece := range numbers[1:] {
			if piece <= place {
				own = max(own, most[place-piece]+1)
			}
		}

		most = append(most, own)
	}

	fmt.Println(most[numbers[0]])
}
