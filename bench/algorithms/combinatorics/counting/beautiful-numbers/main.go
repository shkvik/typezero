package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func isGood(value, a, b int) bool {
	for ; value > 0; value /= 10 {
		if value%10 != a && value%10 != b {
			return false
		}
	}

	return true
}

func main() {
	a, b, length := shared.ReadTriple()
	factorials := shared.NewFactorials(length, modulo)
	total := 0

	for count := 0; count <= length; count++ {
		if isGood(count*a+(length-count)*b, a, b) {
			total = (total + factorials.Choose(length, count)) % modulo
		}
	}

	fmt.Println(total)
}
