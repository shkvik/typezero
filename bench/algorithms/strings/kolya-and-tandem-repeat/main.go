package main

import (
	"algorithms/shared"
	"fmt"
)

func isRepeat(letters string, start, half int) bool {
	for place := start; place < start+half && place+half < len(letters); place++ {
		if letters[place] != letters[place+half] {
			return false
		}
	}

	return true
}

func main() {
	letters := shared.ReadText()
	length := len(letters) + shared.ReadInt()
	best := 0

	for start := range length {
		for half := 1; start+2*half <= length; half++ {
			if isRepeat(letters, start, half) {
				best = max(best, 2*half)
			}
		}
	}

	fmt.Println(best)
}
