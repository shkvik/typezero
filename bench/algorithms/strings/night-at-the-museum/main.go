package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	turns, place := 0, 'a'

	for _, letter := range shared.ReadText() {
		distance := shared.Abs(int(letter - place))
		turns += min(distance, 26-distance)
		place = letter
	}

	fmt.Println(turns)
}
