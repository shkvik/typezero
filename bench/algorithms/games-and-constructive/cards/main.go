package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
	"strings"
)

func main() {
	shared.ReadText()
	cards := shared.ReadText()
	counts := []int{strings.Count(cards, "B"), strings.Count(cards, "G"), strings.Count(cards, "R")}
	different := 0

	for _, count := range counts {
		if count > 0 {
			different++
		}
	}

	isPossible := func(count int) bool {
		switch {
		case different == 1:
			return count > 0
		case different == 3:
			return true
		case len(cards) == 2:
			return count == 0
		}

		return slices.Max(counts) < len(cards)-1 || count < 2
	}

	for index, count := range counts {
		if isPossible(count) {
			fmt.Print("BGR"[index : index+1])
		}
	}

	fmt.Println()
}
