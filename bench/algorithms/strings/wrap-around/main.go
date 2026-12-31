package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func nextState(text string, state int, digit string) int {
	seen := text[:state] + digit
	size := min(len(seen), len(text))

	for !strings.HasSuffix(seen, text[:size]) {
		size--
	}

	return size
}

func main() {
	length := shared.ReadInt()
	text := shared.ReadText()
	steps := make([][2]int, len(text))

	for state := range steps {
		steps[state] = [2]int{nextState(text, state, "0"), nextState(text, state, "1")}
	}

	without := 0

	for start := range steps {
		ways := make([]int, len(text)+1)
		ways[start] = 1

		for range length {
			next := make([]int, len(text)+1)

			for state, targets := range steps {
				next[targets[0]] += ways[state]
				next[targets[1]] += ways[state]
			}

			ways = next
		}

		without += ways[start]
	}

	fmt.Println(1<<length - without)
}
