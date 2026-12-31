package main

import (
	"algorithms/shared"
	"fmt"
)

const (
	modulo = 1_000_000_007
	most   = 52
)

// worlds holds the worlds by the number of changes and the size of the least cut.
type worlds struct {
	changes int
	counts  [][most]int
	// The worlds with a cut of this size or a larger one.
	suffixes [][most + 1]int
	inverses [most]int
}

// pairs counts the ways to make a pair of worlds in a row in place of an edge, by the size of the least cut.
func (w *worlds) pairs(used int) [most + 1]int {
	result := [most + 1]int{}

	for size := 1; size < most; size++ {
		for left := range used {
			result[size] = (result[size] + w.suffixes[left][size]*w.suffixes[used-1-left][size]) % modulo
		}
	}

	return result
}

// take adds some worlds of so many kinds, each with such changes and such a cut, next to each other.
func (w *worlds) take(used, size, kinds int) {
	for row := w.changes; row >= used; row-- {
		for column := most - 1; column > size; column-- {
			choices := 1
			total := w.counts[row][column]

			for copies := 1; copies*used <= row && copies*size < column; copies++ {
				choices = choices * ((kinds + copies - 1) % modulo) % modulo
				choices = choices * w.inverses[copies] % modulo
				total = (total + choices*w.counts[row-copies*used][column-copies*size]) % modulo
			}

			w.counts[row][column] = total
		}
	}
}

func (w *worlds) closeRow(row int) {
	for size := most - 1; size >= 0; size-- {
		w.suffixes[row][size] = (w.suffixes[row][size+1] + w.counts[row][size]) % modulo
	}
}

func main() {
	changes, cut := shared.ReadPair()
	all := &worlds{changes: changes, counts: make([][most]int, changes+1), suffixes: make([][most + 1]int, changes+1)}

	for index := range all.inverses {
		all.inverses[index] = shared.Power(index, modulo-2, modulo)
	}

	all.counts[0][1] = 1
	all.closeRow(0)

	for used := 1; used <= changes; used++ {
		pairs := all.pairs(used)

		for size := 1; size < most-1; size++ {
			kinds := (pairs[size] - pairs[size+1] + modulo) % modulo

			if kinds != 0 {
				all.take(used, size, kinds)
			}
		}

		all.closeRow(used)
	}

	fmt.Println(all.counts[changes][cut])
}
