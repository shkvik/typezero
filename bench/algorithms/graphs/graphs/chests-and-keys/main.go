package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

const far = 1_000_000_000_000

type chest struct {
	steps, prices, locks, goals []int
}

// spread gives out the coins that are left among the keys from this one on.
func (c *chest) spread(state, key, left, paid int) {
	if left == 0 {
		c.goals[state] = min(c.goals[state], paid)

		return
	}
	if key == len(c.prices) {
		return
	}

	step := c.steps[key]
	room := c.prices[key] - state/step%5

	for own := 0; own <= min(room, left); own++ {
		cost := 0

		if own > 0 {
			cost = c.locks[key]
		}

		c.spread(state+own*step, key+1, left-own, paid+cost)
	}
}

func main() {
	_, keys := shared.ReadPair()
	coins, prices := shared.ReadInts(), shared.ReadInts()
	steps := []int{1}

	for key := range keys {
		steps = append(steps, steps[key]*5)
	}

	costs := slices.Repeat([]int{far}, steps[keys])
	costs[0] = 0

	for _, own := range coins {
		next := &chest{steps, prices, shared.ReadInts(), slices.Repeat([]int{far}, len(costs))}

		for state, paid := range costs {
			if paid < far {
				next.spread(state, 0, own, paid)
			}
		}

		costs = next.goals
	}

	best := slices.Min(costs)

	if best == far {
		best = -1
	}

	fmt.Println(best)
}
