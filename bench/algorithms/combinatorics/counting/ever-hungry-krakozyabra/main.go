package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

// tails looks through the sets of digits that can be left after the noughts.
type tails struct {
	lower, upper string
	digits       [10]int
}

func (t *tails) count(digit, left int) int {
	if digit > 9 {
		t.digits[0] = left

		if left < len(t.upper) && t.fits(0, true, true) {
			return 1
		}

		return 0
	}

	found := 0

	for taken := 0; taken <= left; taken++ {
		t.digits[digit] = taken
		found += t.count(digit+1, left-taken)
	}

	return found
}

func (t *tails) fits(place int, isLow, isHigh bool) bool {
	if !isLow && !isHigh || place == len(t.upper) {
		return true
	}

	from, to := 0, 9

	if isLow {
		from = int(t.lower[place] - '0')
	}
	if isHigh {
		to = int(t.upper[place] - '0')
	}

	for digit := from; digit <= to; digit++ {
		if t.digits[digit] == 0 {
			continue
		}

		t.digits[digit]--
		isFound := t.fits(place+1, isLow && digit == from, isHigh && digit == to)
		t.digits[digit]++

		if isFound {
			return true
		}
	}

	return false
}

func main() {
	words := shared.ReadWords()
	lower := strings.Repeat("0", len(words[1])-len(words[0])) + words[0]
	own := tails{lower: lower, upper: words[1]}
	fmt.Println(own.count(1, len(own.upper)))
}
