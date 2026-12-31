package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 998_244_353

func withPrefix(factorials *shared.Factorials, left, actions int) int {
	total, lower, bound := 0, 0, -1
	upper := min(left, 1)

	for mins := 0; mins <= actions; mins++ {
		least := max(0, 2*mins-actions)

		if least >= left {
			break
		}

		for bound < least-1 {
			bound++
			lower = (lower + factorials.Choose(mins, bound)) % modulo
		}

		total = (total + upper - lower + modulo) % modulo
		upper = (2*upper - factorials.Choose(mins, left-1) + modulo) % modulo
		lower = (2*lower - factorials.Choose(mins, bound) + modulo) % modulo
	}

	return total
}

func withoutPrefix(factorials *shared.Factorials, left, actions int) int {
	if actions < left {
		return 0
	}

	return factorials.Choose((actions-left)/2+left, left)
}

func main() {
	half, actions := shared.ReadPair()
	left := half - actions
	factorials := shared.NewFactorials(half+1, modulo)
	fmt.Println((withPrefix(factorials, left, actions) + withoutPrefix(factorials, left, actions)) % modulo)
}
