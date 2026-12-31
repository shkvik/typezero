package main

import (
	"algorithms/shared"
	"fmt"
)

func newTable(humps int) [][]int {
	table := make([][]int, 5)

	for height := range table {
		table[height] = make([]int, humps+2)
	}

	return table
}

func main() {
	count, humps := shared.ReadPair()
	// The camels by the last height and the number of humps, going up or down at the end.
	up, down := newTable(humps), newTable(humps)

	for second := 2; second < 5; second++ {
		up[second][1] = second - 1
	}

	for place := 3; place <= count; place++ {
		nextUp, nextDown := newTable(humps), newTable(humps)

		for before := 1; before < 5; before++ {
			for height := 1; height < 5; height++ {
				for hump := 1; hump <= humps; hump++ {
					if height > before {
						nextUp[height][hump] += up[before][hump]
						nextUp[height][hump+1] += down[before][hump]
					} else if height < before {
						nextDown[height][hump] += up[before][hump] + down[before][hump]
					}
				}
			}
		}

		up, down = nextUp, nextDown
	}

	camels := 0

	for _, row := range down {
		camels += row[humps]
	}

	fmt.Println(camels)
}
