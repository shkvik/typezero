package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func sumTo(count int) int {
	counts := [2]int{}

	for left, stage := count, 0; left > 0; stage++ {
		own := min(1<<stage, left)
		counts[stage%2] += own
		left -= own
	}

	first, second := counts[0]%modulo, counts[1]%modulo

	return (first*first + second*(second+1)) % modulo
}

func main() {
	from, to := shared.ReadPair()
	fmt.Println((sumTo(to) - sumTo(from-1) + modulo) % modulo)
}
