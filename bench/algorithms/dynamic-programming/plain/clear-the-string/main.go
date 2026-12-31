package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	length := shared.ReadInt()
	text := shared.ReadText()
	// The fewest moves for each part of the text.
	best := make([][]int, length+2)

	for from := range best {
		best[from] = make([]int, length+1)
	}

	for from := length - 1; from >= 0; from-- {
		for to := from + 1; to <= length; to++ {
			fewest := 1 + best[from+1][to]

			for middle := from + 1; middle < to; middle++ {
				if text[middle] == text[from] {
					fewest = min(fewest, best[from+1][middle]+best[middle][to])
				}
			}

			best[from][to] = fewest
		}
	}

	fmt.Println(best[0][length])
}
