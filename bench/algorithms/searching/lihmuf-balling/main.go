package main

import (
	"algorithms/shared"
	"fmt"
)

func common(a, b int) int {
	if b == 0 {
		return a
	}

	return common(b, a%b)
}

func balls(step, boxes int) int {
	divisor := common(step, boxes)
	sum := 0

	if divisor > 1 {
		sum = boxes
	}

	for round := range step / divisor {
		from := round*boxes/(step-1) + 1
		to := ((round+1)*boxes - 1) / step

		if from <= to {
			count := to - from + 1
			sum += (from+to)*count/2*step - round*boxes*count
		}
	}

	return sum
}

func main() {
	boxes, most := shared.ReadPair()
	best, largest := 1, 0

	for step := 2; step <= most; step++ {
		if own := balls(step, boxes); own > largest {
			best, largest = step, own
		}
	}

	fmt.Println(best)
}
