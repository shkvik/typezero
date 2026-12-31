package main

import (
	"algorithms/shared"
	"fmt"
)

// jump is where a pair of choices leads in some games and how many points both players get there.
type jump struct {
	goal, first, second int
}

func wins(own, other int) int {
	if (own+3-other)%3 == 1 {
		return 1
	}

	return 0
}

func main() {
	games, a, b := shared.ReadTriple()
	choices := []int{}

	for range 6 {
		choices = append(choices, shared.ReadInts()...)
	}

	jumps := make([]jump, 9)

	for state := range jumps {
		goal := (choices[state]-1)*3 + choices[state+9] - 1
		jumps[state] = jump{goal, wins(state/3, state%3), wins(state%3, state/3)}
	}

	state := (a-1)*3 + b - 1
	first, second := 0, 0

	for left := games; left > 0; left /= 2 {
		if left%2 == 1 {
			own := jumps[state]
			state = own.goal
			first += own.first
			second += own.second
		}

		twice := make([]jump, 9)

		for index, own := range jumps {
			next := jumps[own.goal]
			twice[index] = jump{next.goal, own.first + next.first, own.second + next.second}
		}

		jumps = twice
	}

	fmt.Println(first, second)
}
