package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	shared.ReadInt()
	times := shared.ReadInts()
	span := shared.ReadInt()
	most := 0

	for _, start := range times {
		count := 0

		for _, time := range times {
			if time >= start && time <= start+span {
				count++
			}
		}

		most = max(most, count)
	}

	fmt.Println(most)
}
