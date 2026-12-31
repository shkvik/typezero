package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func isPart(word, part string) bool {
	place := 0

	for index := range word {
		if place < len(part) && word[index] == part[place] {
			place++
		}
	}

	return place == len(part)
}

func main() {
	from, to := shared.ReadText(), shared.ReadText()
	isEnough := true

	for _, letter := range to {
		isEnough = isEnough && strings.Count(from, string(letter)) >= strings.Count(to, string(letter))
	}

	switch {
	case !isEnough:
		fmt.Println("need tree")
	case len(from) == len(to):
		fmt.Println("array")
	case isPart(from, to):
		fmt.Println("automaton")
	default:
		fmt.Println("both")
	}
}
