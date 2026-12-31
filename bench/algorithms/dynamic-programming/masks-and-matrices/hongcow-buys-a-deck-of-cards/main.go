package main

import (
	"algorithms/shared"
	"fmt"
	"math"
	"strconv"
)

const width = 121

func main() {
	count := shared.ReadInt()
	isRed, reds, blues := make([]bool, count), make([]int, count), make([]int, count)

	for card := range count {
		words := shared.ReadWords()
		isRed[card] = words[0] == "R"
		reds[card], _ = strconv.Atoi(words[1])
		blues[card], _ = strconv.Atoi(words[2])
	}

	all := 1 << count
	// The most blue tokens that are saved, by the set of cards and the saved red tokens; -1 if it can not be.
	saved := make([][width]int, all)

	for mask := range saved {
		for red := range width {
			saved[mask][red] = -1
		}
	}

	saved[0][0] = 0

	for mask, row := range saved {
		redCards, blueCards := 0, 0

		for card, isOwn := range isRed {
			if mask>>card&1 == 0 {
				continue
			}
			if isOwn {
				redCards++
			} else {
				blueCards++
			}
		}

		for red, blue := range row {
			if blue < 0 {
				continue
			}

			for card := range count {
				if mask>>card&1 == 0 {
					goal := &saved[mask|1<<card][red+min(redCards, reds[card])]
					*goal = max(*goal, blue+min(blueCards, blues[card]))
				}
			}
		}
	}

	best := math.MaxInt

	for red, blue := range saved[all-1] {
		if blue >= 0 {
			best = min(best, max(shared.Sum(reds)-red, shared.Sum(blues)-blue))
		}
	}

	fmt.Println(best + count)
}
