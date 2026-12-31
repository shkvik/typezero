package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 998_244_353

func main() {
	limit, count := shared.ReadPair()
	factorials := shared.NewFactorials(limit, modulo)
	answer := 0

	for least := 1; least <= limit; least++ {
		answer += factorials.Choose(limit/least-1, count-1)
	}

	fmt.Println(answer % modulo)
}
