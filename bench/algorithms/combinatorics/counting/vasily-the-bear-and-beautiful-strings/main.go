package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func main() {
	zeros, ones, wanted := shared.ReadTriple()

	if ones == 0 {
		if (zeros-1)%2 == wanted {
			fmt.Println(1)
		} else {
			fmt.Println(0)
		}

		return
	}

	factorials := shared.NewFactorials(zeros+ones, modulo)
	count := 0

	for leading := 0; leading <= zeros; leading++ {
		rest := zeros - leading + ones - 1
		result := leading % 2

		if rest == 0 {
			result = 1 - result
		}
		if result == wanted {
			count += factorials.Choose(rest, ones-1)
		}
	}

	fmt.Println(count % modulo)
}
