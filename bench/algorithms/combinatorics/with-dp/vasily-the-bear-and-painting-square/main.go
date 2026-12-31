package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007
const masks = 16
const layer = 12

// table has the ways by the covered sides and the number of moves.
type table [][]int

type choice struct {
	mask, moves int
}

func newTable(moves int) table {
	result := make(table, masks)

	for mask := range result {
		result[mask] = make([]int, moves+1)
	}

	return result
}

func (t table) crossed(choices ...choice) table {
	result := newTable(layer)

	for mask, row := range t {
		for count, own := range row {
			for _, next := range choices {
				if own > 0 && count+next.moves <= layer {
					result[mask|next.mask][count+next.moves] += own
				}
			}
		}
	}

	return result
}

func ring() table {
	ways := newTable(layer)
	ways[0][0] = 1

	for side := range 4 {
		own, next := 1<<side, 1<<((side+1)%4)
		ways = ways.crossed(choice{0, 0}, choice{own, 1})
		ways = ways.crossed(choice{0, 0}, choice{own, 1}, choice{next, 1}, choice{own | next, 1}, choice{own | next, 2})
	}

	return ways
}

func covers() table {
	result := newTable(layer)

	for chosen := range 256 {
		mask, count, isRight := 0, 0, true

		for index, shape := range []int{1, 2, 4, 8, 3, 6, 12, 9} {
			if chosen>>index&1 == 1 {
				isRight = isRight && mask&shape == 0
				mask |= shape
				count++
			}
		}
		if isRight {
			result[mask][count]++
		}
	}

	return result
}

func (t table) grown(ways table, isApart bool) table {
	moves := len(t[0]) - 1
	result := newTable(moves)

	for mask, row := range t {
		for count, own := range row {
			if own == 0 {
				continue
			}

			for extra, factors := range ways {
				if isApart && mask&extra != 0 {
					continue
				}

				goal := result[mask|extra]

				for more := 0; more <= min(layer, moves-count); more++ {
					goal[count+more] = (goal[count+more] + own*factors[more]) % modulo
				}
			}
		}
	}

	return result
}

func main() {
	levels, moves := shared.ReadPair()
	start, rings, cover := newTable(moves), ring(), covers()
	start[0][0] = 1
	states := start.grown(cover, true)

	for range levels {
		states = states.grown(rings, false).grown(cover, true)
	}

	answer := 0

	for _, row := range states {
		answer += row[moves]
	}

	for factor := 1; factor <= moves; factor++ {
		answer = answer % modulo * factor
	}

	fmt.Println(answer % modulo)
}
