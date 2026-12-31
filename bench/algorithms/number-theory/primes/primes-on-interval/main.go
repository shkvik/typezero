package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	from, to, needed := shared.ReadTriple()
	isComposite := make([]bool, to+1)
	sums := []int{0, 0}

	for number := 2; number <= to; number++ {
		if isComposite[number] {
			sums = append(sums, sums[number-1])
			continue
		}

		sums = append(sums, sums[number-1]+1)

		for other := number * number; other <= to; other += number {
			isComposite[other] = true
		}
	}

	isEnough := func(length int) bool {
		for start := from; start+length-1 <= to; start++ {
			if sums[start+length-1]-sums[start-1] < needed {
				return false
			}
		}

		return true
	}

	low, high := 0, to-from+2

	for high-low > 1 {
		middle := (low + high) / 2

		if isEnough(middle) {
			high = middle
		} else {
			low = middle
		}
	}
	if high > to-from+1 {
		high = -1
	}

	fmt.Println(high)
}
