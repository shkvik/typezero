package main

import (
	"algorithms/shared"
	"bufio"
	"fmt"
	"os"
	"slices"
)

const modulo = 998_244_353

func main() {
	height := shared.ReadInt()
	size := 1 << height
	factorials := shared.NewFactorials(size, modulo)
	sums := slices.Repeat([]int{1}, size+1)

	for level := height - 1; level >= 0; level-- {
		half := 1 << level
		orders := 2 * factorials.Of(half) % modulo
		next := make([]int, size+1)

		for player := 1; player <= size; player++ {
			own := factorials.Choose(size-player-half, half-1) * orders % modulo
			next[player] = (next[player-1] + own*sums[player-1]) % modulo
		}

		sums = next
	}

	out := bufio.NewWriter(os.Stdout)
	defer out.Flush()

	for _, sum := range sums[:size] {
		fmt.Fprintln(out, sum)
	}
}
