package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	shared.ReadInt()
	figures := shared.ReadInts()
	points := 0

	for index := 1; index < len(figures); index++ {
		pair := figures[index-1] * figures[index]

		if pair == 6 {
			fmt.Println("Infinite")

			return
		}

		points += 4

		if pair == 2 {
			points--
		}
		if index > 1 && slices.Equal(figures[index-2:index+1], []int{3, 1, 2}) {
			points--
		}
	}

	fmt.Println("Finite")
	fmt.Println(points)
}
