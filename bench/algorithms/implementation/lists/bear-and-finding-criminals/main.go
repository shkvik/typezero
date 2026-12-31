package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	cities, home := shared.ReadPair()
	criminals := shared.ReadInts()
	caught := criminals[home-1]

	for distance := 1; distance < cities; distance++ {
		left, right := home-1-distance, home-1+distance
		count := shared.At(criminals, left) + shared.At(criminals, right)
		isPaired := left >= 0 && right < cities

		if !isPaired || count == 2 {
			caught += count
		}
	}

	fmt.Println(caught)
}
