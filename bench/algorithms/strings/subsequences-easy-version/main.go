package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	length, wanted := shared.ReadPair()
	queue := []string{shared.ReadText()}
	seen := map[string]bool{queue[0]: true}
	cost := 0

	for head := 0; head < len(queue) && head < wanted; head++ {
		text := queue[head]
		cost += length - len(text)

		for place := range text {
			shorter := text[:place] + text[place+1:]

			if !seen[shorter] {
				seen[shorter] = true
				queue = append(queue, shorter)
			}
		}
	}
	if len(queue) < wanted {
		cost = -1
	}

	fmt.Println(cost)
}
