package main

import (
	"algorithms/shared"
	"fmt"
)

const (
	modulo = 1_000_000_007
	half   = 500_000_004
)

// part is the trees of a size with such a largest matching; if the root is covered, it is in all of them.
type part struct {
	size, matching int
	isCovered      bool
	ways           int
}

type trees struct {
	factorials    *shared.Factorials
	free, covered [][]int
}

func (t *trees) parts(size int) []part {
	result := []part{}

	for matching := range size/2 + 1 {
		if ways := t.free[size][matching]; ways > 0 {
			result = append(result, part{size, matching, false, ways})
		}
		if ways := t.covered[size][matching]; ways > 0 {
			result = append(result, part{size, matching, true, ways})
		}
	}

	return result
}

// include puts two trees under a new root.
func (t *trees) include(size int, first, second part, share int) {
	matching := first.matching + second.matching
	ways := first.ways * second.ways % modulo * share % modulo
	labels := t.factorials.Choose(size-1, first.size)
	own := ways * labels % modulo * size % modulo

	if first.isCovered && second.isCovered {
		t.free[size][matching] = (t.free[size][matching] + own) % modulo
	} else {
		t.covered[size][matching+1] = (t.covered[size][matching+1] + own) % modulo
	}
}

func main() {
	count, wanted := shared.ReadPair()
	all := &trees{shared.NewFactorials(count, modulo), make([][]int, count+1), make([][]int, count+1)}

	for size := range count + 1 {
		all.free[size], all.covered[size] = make([]int, count+1), make([]int, count+1)
	}

	all.free[1][0] = 1

	for size := 2; size <= count; size++ {
		for _, own := range all.parts(size - 1) {
			all.include(size, own, part{0, 0, true, 1}, 1)
		}

		for first := 1; first < size-1; first++ {
			others := all.parts(size - 1 - first)

			for _, own := range all.parts(first) {
				for _, other := range others {
					all.include(size, own, other, half)
				}
			}
		}
	}

	total := 0

	if wanted <= count {
		total = (all.free[count][wanted] + all.covered[count][wanted]) % modulo
	}

	fmt.Println(total * shared.Power(count, modulo-2, modulo) % modulo)
}
