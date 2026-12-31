package main

import (
	"algorithms/shared"
	"fmt"
)

type piece struct{ from, to int }

func (p piece) size() int {
	return p.to - p.from + 1
}

func (p piece) halves(middle int) []piece {
	parts := []piece{}

	if p.from < middle {
		parts = append(parts, piece{p.from, min(p.to, middle-1)})
	}
	if p.to > middle {
		parts = append(parts, piece{max(p.from, middle+1) - middle, p.to - middle})
	}

	return parts
}

func longest(first, second piece, level int) int {
	middle := 1 << (level - 1)
	whole := piece{1, 2*middle - 1}

	if first == whole {
		return second.size()
	}
	if second == whole {
		return first.size()
	}

	best := max(0, piece{max(first.from, second.from), min(first.to, second.to)}.size())

	if level == 1 {
		return best
	}

	for _, one := range first.halves(middle) {
		for _, other := range second.halves(middle) {
			if min(one.size(), other.size()) > best {
				best = max(best, longest(one, other, level-1))
			}
		}
	}

	return best
}

func main() {
	numbers := shared.ReadInts()
	fmt.Println(longest(piece{numbers[0], numbers[1]}, piece{numbers[2], numbers[3]}, 30))
}
