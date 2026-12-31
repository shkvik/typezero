package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

const (
	// A move costs this much and a change of the piece one more, so that both fit into one number.
	step  = 1_000_000
	never = 1_000_000_000_000
)

// canMove knows the knight, the bishop and the rook.
func canMove(piece, rows, columns int) bool {
	switch piece {
	case 0:
		return rows*columns == 2
	case 1:
		return rows == columns
	}

	return rows == 0 || columns == 0
}

// distances gives the least costs between all the squares with all the pieces.
func distances(size int) [][]int {
	all := size * size * 3
	table := make([][]int, all)

	for from := range table {
		table[from] = slices.Repeat([]int{never}, all)

		for to := range all {
			square, other := from/3, to/3
			rows, columns := shared.Abs(square/size-other/size), shared.Abs(square%size-other%size)

			if from == to {
				table[from][to] = 0
			} else if square == other {
				table[from][to] = step + 1
			} else if from%3 == to%3 && canMove(from%3, rows, columns) {
				table[from][to] = step
			}
		}
	}

	for middle, second := range table {
		for _, line := range table {
			first := line[middle]

			if first == never {
				continue
			}

			for to, rest := range second {
				line[to] = min(line[to], first+rest)
			}
		}
	}

	return table
}

func main() {
	size := shared.ReadInt()
	places := make([]int, size*size)

	for row := range size {
		for column, value := range shared.ReadInts() {
			places[value-1] = row*size + column
		}
	}

	table := distances(size)
	costs := [3]int{}

	for index := 1; index < len(places); index++ {
		from, to := places[index-1]*3, places[index]*3
		next := [3]int{}

		for piece := range next {
			next[piece] = min(costs[0]+table[from][to+piece], costs[1]+table[from+1][to+piece], costs[2]+table[from+2][to+piece])
		}

		costs = next
	}

	cost := min(costs[0], costs[1], costs[2])
	fmt.Println(cost/step, cost%step)
}
