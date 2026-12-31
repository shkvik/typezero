package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	heavier := make([]int, 3)

	for range 3 {
		result := shared.ReadText()
		winner := result[2]

		if result[1] == '>' {
			winner = result[0]
		}

		heavier[winner-'A']++
	}

	order := ""

	for wins := range 3 {
		if coin := slices.Index(heavier, wins); coin >= 0 {
			order += "ABC"[coin : coin+1]
		}
	}
	if len(order) == 3 {
		fmt.Println(order)
	} else {
		fmt.Println("Impossible")
	}
}
