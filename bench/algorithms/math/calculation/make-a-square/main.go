package main

import (
	"algorithms/shared"
	"fmt"
	"math"
)

func main() {
	digits := shared.ReadText()
	best := -1

	for mask := 1; mask < 1<<len(digits); mask++ {
		value, removed := 0, 0
		isPlain := true

		for index, digit := range digits {
			if mask>>index&1 == 0 {
				removed++
				continue
			}

			isPlain = isPlain && (value > 0 || digit != '0')
			value = value*10 + int(digit-'0')
		}

		root := int(math.Round(math.Sqrt(float64(value))))

		if isPlain && root*root == value && (best < 0 || removed < best) {
			best = removed
		}
	}

	fmt.Println(best)
}
