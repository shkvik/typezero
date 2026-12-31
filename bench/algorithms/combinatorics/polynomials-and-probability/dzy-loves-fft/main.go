package main

import (
	"algorithms/shared"
	"bufio"
	"fmt"
	"os"
)

type random struct {
	state int
}

func (r *random) index(limit int) int {
	r.state = (r.state*37 + 10007) % 1_000_000_007

	return r.state % limit
}

func (r *random) shuffle(list []int) {
	for index := range list {
		other := r.index(index + 1)
		list[index], list[other] = list[other], list[index]
	}
}

func main() {
	size, ones, seed := shared.ReadTriple()
	own := random{seed}
	a, b := make([]int, size), make([]int, size)

	for index := range size {
		a[index] = index + 1

		if index < ones {
			b[index] = 1
		}
	}

	own.shuffle(a)
	own.shuffle(b)
	places, marked := make([]int, size+1), []int{}

	for index, value := range a {
		places[value] = index

		if b[index] == 1 {
			marked = append(marked, index)
		}
	}

	// One of the largest numbers fits as a rule; if not, there are few ones to look through.
	largest := func(index int) int {
		for value := size; value > max(0, size-40); value-- {
			if place := places[value]; place <= index && b[index-place] == 1 {
				return value
			}
		}

		best := 0

		for _, place := range marked {
			if place > index {
				break
			}

			best = max(best, a[index-place])
		}

		return best
	}

	out := bufio.NewWriter(os.Stdout)
	defer out.Flush()

	for index := range size {
		fmt.Fprintln(out, largest(index))
	}
}
