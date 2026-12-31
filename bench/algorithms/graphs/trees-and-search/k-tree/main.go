package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

// paths counts the paths of such a weight where no edge is heavier than the limit.
func paths(weight, most int) int {
	ways := []int{1}

	for sum := 1; sum <= weight; sum++ {
		ways = append(ways, shared.Sum(ways[max(0, sum-most):])%modulo)
	}

	return ways[weight]
}

func main() {
	weight, children, needed := shared.ReadTriple()
	fmt.Println((paths(weight, children) - paths(weight, needed-1) + modulo) % modulo)
}
