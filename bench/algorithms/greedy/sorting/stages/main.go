package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	_, wanted := shared.ReadPair()
	letters := []byte(shared.ReadText())
	slices.Sort(letters)
	last, taken, sum := byte(0), 0, 0

	for _, letter := range letters {
		if taken < wanted && letter >= last+2 {
			last = letter
			taken++
			sum += int(letter-'a') + 1
		}
	}
	if taken < wanted {
		sum = -1
	}

	fmt.Println(sum)
}
