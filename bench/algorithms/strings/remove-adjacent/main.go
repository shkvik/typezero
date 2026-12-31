package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func find(letters []byte, letter byte) int {
	for place, own := range letters {
		isBefore := place > 0 && letters[place-1] == letter-1
		isAfter := place+1 < len(letters) && letters[place+1] == letter-1

		if own == letter && (isBefore || isAfter) {
			return place
		}
	}

	return -1
}

func main() {
	size := shared.ReadInt()
	letters := []byte(shared.ReadText())

	for letter := byte('z'); letter > 'a'; letter-- {
		for place := find(letters, letter); place >= 0; place = find(letters, letter) {
			letters = slices.Delete(letters, place, place+1)
		}
	}

	fmt.Println(size - len(letters))
}
