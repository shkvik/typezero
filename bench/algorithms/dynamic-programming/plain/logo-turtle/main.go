package main

import (
	"algorithms/shared"
	"fmt"
)

type state struct {
	index, left, direction int
}

func farthest(commands string, known map[state]int, now state) int {
	if now.left < 0 || now.index == len(commands) {
		if now.left >= 0 && now.left%2 == 0 {
			return 0
		}

		return -1000
	}
	if saved, isKnown := known[now]; isKnown {
		return saved
	}

	walk, turn := state{now.index + 1, now.left - 1, now.direction}, state{now.index + 1, now.left, -now.direction}

	if commands[now.index] == 'F' {
		walk.left, turn.left = turn.left, walk.left
	}

	best := max(now.direction+farthest(commands, known, walk), farthest(commands, known, turn))
	known[now] = best

	return best
}

func main() {
	commands := shared.ReadText()
	changes := shared.ReadInt()
	known := map[state]int{}
	fmt.Println(max(farthest(commands, known, state{0, changes, 1}), farthest(commands, known, state{0, changes, -1})))
}
