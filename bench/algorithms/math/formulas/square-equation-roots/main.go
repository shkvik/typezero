package main

import (
	"algorithms/shared"
	"fmt"
	"math"
)

func rootUp(value int) int {
	root := int(math.Sqrt(float64(value)))

	for root*root < value {
		root++
	}

	for root > 0 && (root-1)*(root-1) >= value {
		root--
	}

	return root
}

func main() {
	n, m := shared.ReadPair()
	changes := make([]int, 2*n+2)
	irrational := 0

	for b := 1; b <= n; b++ {
		lowest := max(0, b*b-m)
		from := rootUp(lowest)
		squares := b - from
		irrational += b*b - lowest - squares

		if squares > 0 {
			changes[1]++
			changes[b-from+1]--
			changes[b+from]++
			changes[2*b]--
		}
	}

	covered, whole := 0, 0

	for _, change := range changes {
		covered += change

		if covered > 0 {
			whole++
		}
	}

	fmt.Println(2*irrational + whole)
}
