package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 998_244_353

// pairs counts the ways to choose two of the trees, maybe the same.
func pairs(count int) int {
	return count * (count + 1) % modulo * ((modulo + 1) / 2) % modulo
}

func triples(count int) int {
	return count * (count + 1) % modulo * (count + 2) % modulo * shared.Power(6, modulo-2, modulo) % modulo
}

func main() {
	depth := shared.ReadInt()
	// The trees of each depth where a vertex has at most two children, and their sums.
	trees, sums := []int{1}, []int{0, 1}

	for level := 1; level <= depth; level++ {
		last, small := trees[level-1], sums[level-1]
		own := (last + last*small + pairs(last)) % modulo
		trees = append(trees, own)
		sums = append(sums, (sums[level]+own)%modulo)
	}

	last, small := trees[depth-1], sums[depth-1]
	three := (triples(last) + pairs(last)*small + last*pairs(small)) % modulo
	answer := 2*(trees[depth]+three) - 1

	for level := 1; level < depth; level++ {
		split := (trees[level] - trees[level-1] + modulo) % modulo
		other := (trees[depth-1-level] - 1 + modulo) % modulo
		answer = (answer + split*other) % modulo
	}

	fmt.Println(answer % modulo)
}
