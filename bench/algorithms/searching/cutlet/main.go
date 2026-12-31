package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

const never = 1_000_000_000

// window gives the smallest value among those pushed for the last "width" places.
type window struct {
	width  int
	values [][2]int
}

func (w *window) push(place, value int) {
	for len(w.values) > 0 && w.values[len(w.values)-1][1] >= value {
		w.values = w.values[:len(w.values)-1]
	}

	w.values = append(w.values, [2]int{place, value})

	for w.values[0][0] < place-w.width {
		w.values = w.values[1:]
	}
}

func (w *window) smallest() int {
	return w.values[0][1]
}

func main() {
	size, periods := shared.ReadPair()
	best := slices.Repeat([]int{never}, size+1)
	best[0] = 0

	for range periods {
		from, to := shared.ReadPair()
		next := slices.Clone(best)
		twice, once := window{width: to - from}, window{width: to - from}

		for place := 0; place <= min(size, to); place++ {
			twice.push(place, best[place])
			next[place] = min(next[place], twice.smallest()+2)
		}

		for place := to; place >= 0; place-- {
			value := never

			if to-place <= size {
				value = best[to-place]
			}

			once.push(to-place, value)

			if place <= size {
				next[place] = min(next[place], once.smallest()+1)
			}
		}

		best = next
	}
	if best[size] >= never {
		fmt.Println("Hungry")
	} else {
		fmt.Println("Full")
		fmt.Println(best[size])
	}
}
