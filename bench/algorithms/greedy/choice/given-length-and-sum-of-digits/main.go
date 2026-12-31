package main

import (
	"algorithms/shared"
	"fmt"
)

func smallest(length, left int) string {
	digits := make([]byte, length)

	for place := range digits {
		least := 0

		if place == 0 && length > 1 {
			least = 1
		}

		digit := max(least, left-9*(length-place-1))
		digits[place] = byte('0' + digit)
		left -= digit
	}

	return string(digits)
}

func largest(length, left int) string {
	digits := make([]byte, length)

	for place := range digits {
		digit := min(9, left)
		digits[place] = byte('0' + digit)
		left -= digit
	}

	return string(digits)
}

func main() {
	length, sum := shared.ReadPair()

	if sum <= 9*length && (sum > 0 || length == 1) {
		fmt.Println(smallest(length, sum), largest(length, sum))
	} else {
		fmt.Println("-1 -1")
	}
}
