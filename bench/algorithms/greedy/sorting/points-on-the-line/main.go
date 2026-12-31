package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	_, diameter := shared.ReadPair()
	points := shared.ReadInts()
	most := 0

	for _, low := range points {
		kept := 0

		for _, point := range points {
			if point >= low && point <= low+diameter {
				kept++
			}
		}

		most = max(most, kept)
	}

	fmt.Println(len(points) - most)
}
