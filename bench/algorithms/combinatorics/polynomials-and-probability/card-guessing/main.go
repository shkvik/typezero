package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 998_244_353

func squared(values []int) []int {
	result := make([]int, len(values)*2-1)

	for first, value := range values {
		for second, other := range values {
			result[first+second] = (result[first+second] + value*other) % modulo
		}
	}

	return result
}

func main() {
	suit, memory := shared.ReadPair()
	cards := 4 * suit
	factorials := shared.NewFactorials(cards, modulo)
	smallest := make([]int, cards+1)

	for least := 1; least <= suit; least++ {
		choices := []int{}

		for taken := least; taken <= suit; taken++ {
			choices = append(choices, factorials.Choose(suit, taken))
		}

		for extra, ways := range squared(squared(choices)) {
			smallest[4*least+extra] += ways
		}
	}

	total := 0

	for known := 0; known <= min(memory, cards-1); known++ {
		inverse := shared.Power(factorials.Choose(cards, known), modulo-2, modulo)
		expected := smallest[known] % modulo * inverse % modulo
		chance := (suit - expected + modulo) * shared.Power(cards-known, modulo-2, modulo) % modulo

		if known == memory {
			chance *= cards - memory
		}

		total = (total + chance) % modulo
	}

	fmt.Println(total)
}
