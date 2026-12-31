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

func main() {
	startA, endA, periodA := shared.ReadTriple()
	startB, endB, periodB := shared.ReadTriple()
	step := common(periodA, periodB)
	lengthA, lengthB := endA-startA+1, endB-startB+1
	shift := ((startB-startA)%step + step) % step
	later := min(lengthA-shift, lengthB)
	earlier := min(lengthB-step+shift, lengthA)
	fmt.Println(max(0, later, earlier))
}
