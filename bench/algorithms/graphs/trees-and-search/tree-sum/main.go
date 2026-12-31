package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 998_244_353

func main() {
	count := shared.ReadInt()

	if count%2 == 1 {
		fmt.Println(0)

		return
	}

	factorials := shared.NewFactorials(count, modulo)
	trees := make([]int, count+1)

	for size := range trees {
		trees[size] = shared.Power(size, size-1, modulo)
	}

	total := 0
	// An edge between the first and the last vertex splits the tree into two parts.
	for size := 1; size < count; size++ {
		pairs := trees[size] * trees[count-size] % modulo
		own := factorials.Choose(count-2, size-1) * pairs % modulo

		if size%2 == 1 {
			own = modulo - own
		}

		total = (total + own) % modulo
	}

	fmt.Println(total)
}
