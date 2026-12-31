package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	a, b := shared.ReadPair()
	size := a + b
	count := 0

	for first := 1; first <= size; {
		times := size / first
		last := size / times
		leastA, leastB := (a+times)/(times+1), (b+times)/(times+1)
		mostA, mostB := a/times, b/times

		if leastA <= mostA && leastB <= mostB {
			from := max(first, leastA+leastB)
			to := min(last, mostA+mostB)
			count += max(0, to-from+1)
		}

		first = last + 1
	}

	fmt.Println(count)
}
