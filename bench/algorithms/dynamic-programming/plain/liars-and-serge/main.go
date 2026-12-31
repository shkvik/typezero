package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 777_777_777

func newTable(size int) [][]int {
	table := make([][]int, size)

	for row := range table {
		table[row] = make([]int, size)
	}

	return table
}

func main() {
	people, liars := shared.ReadPair()
	choose := newTable(people + 1)

	for row := range choose {
		choose[row][0] = 1

		for taken := 1; taken <= row; taken++ {
			choose[row][taken] = (choose[row-1][taken-1] + choose[row-1][taken]) % modulo
		}
	}

	// The ways by the people who have answered and by the liars among them.
	ways := newTable(people + 1)
	ways[0][0] = 1

	for answer := 1; answer <= people; answer++ {
		next := newTable(people + 1)

		for used, row := range ways {
			for lying, count := range row {
				if count == 0 {
					continue
				}

				for said := 0; said <= people-used; said++ {
					added := said

					if said == answer {
						added = 0
					}

					goal := &next[used+said][lying+added]
					*goal = (*goal + count*choose[people-used][said]) % modulo
				}
			}
		}

		ways = next
	}

	fmt.Println(ways[people][liars])
}
