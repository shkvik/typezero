package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	sizes, places := shared.ReadInts(), shared.ReadInts()
	free := sizes[0] * sizes[1]

	if places[0] != places[2] || places[1] != places[3] {
		free -= sizes[3] * sizes[4]
	}

	fmt.Println(shared.Power(sizes[2], free, 1_000_000_007))
}
