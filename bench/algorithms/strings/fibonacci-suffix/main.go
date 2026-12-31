package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

const (
	direct = 16
	many   = 2_000_000_000_000_000_000
)

func occurrences(text, part string) int {
	count := 0

	for place := range text {
		if strings.HasPrefix(text[place:], part) {
			count++
		}
	}

	return count
}

func count(words []string, number int, part string) int {
	counts := make([]int, len(words))

	for index, word := range words {
		counts[index] = occurrences(word, part)
	}
	if number <= direct {
		return counts[number]
	}

	cross := [2]int{
		counts[direct] - counts[direct-1] - counts[direct-2],
		counts[direct-1] - counts[direct-2] - counts[direct-3],
	}

	before, last := counts[direct-1], counts[direct]

	for index := direct + 1; index <= number; index++ {
		before, last = last, min(many, before+last+cross[(index-direct)%2])
	}

	return last
}

func main() {
	number, order, limit := shared.ReadTriple()
	words := []string{"0", "1"}

	for len(words) <= direct {
		words = append(words, words[len(words)-2]+words[len(words)-1])
	}

	whole := words[min(number, direct)]
	rest, result := order, ""

	for len(result) < limit {
		if result != "" && strings.HasSuffix(whole, result) {
			rest--

			if rest == 0 {
				break
			}
		}

		zeros := count(words, number, result+"0")

		if rest <= zeros {
			result += "0"
		} else {
			rest -= zeros
			result += "1"
		}
	}

	fmt.Println(result)
}
