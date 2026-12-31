package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	stones, colors := shared.ReadText(), shared.ReadText()
	place := 0

	for index := range colors {
		if stones[place] == colors[index] {
			place++
		}
	}

	fmt.Println(place + 1)
}
