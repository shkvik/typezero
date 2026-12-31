package main

import (
	"algorithms/shared"
	"fmt"
	"strconv"
)

func main() {
	presses := [][]int{shared.ReadInts(), shared.ReadInts(), shared.ReadInts()}

	for row := range 3 {
		line := ""

		for column := range 3 {
			sum := 0

			for other := range 3 {
				for place := range 3 {
					if shared.Abs(row-other)+shared.Abs(column-place) <= 1 {
						sum += presses[other][place]
					}
				}
			}

			line += strconv.Itoa(1 - sum%2)
		}

		fmt.Println(line)
	}
}
