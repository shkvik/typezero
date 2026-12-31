package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

// count gives the numbers that fit the text, if the letters X have one digit.
func count(text string, same rune) int {
	ways := make([]int, 25)
	ways[0] = 1

	for index, symbol := range text {
		if symbol == 'X' {
			symbol = same
		}

		next := make([]int, 25)

		for digit := '0'; digit <= '9'; digit++ {
			if symbol != '_' && symbol != digit || digit == '0' && index == 0 && len(text) > 1 {
				continue
			}

			for rest, way := range ways {
				next[(rest*10+int(digit-'0'))%25] += way
			}
		}

		ways = next
	}

	return ways[0]
}

func main() {
	text := shared.ReadText()
	last := '0'

	if strings.Contains(text, "X") {
		last = '9'
	}

	answer := 0

	for same := '0'; same <= last; same++ {
		answer += count(text, same)
	}

	fmt.Println(answer)
}
