package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

type race struct {
	votes, times []int
	seats, left  int
}

// outcome is 1 for a sure seat, 2 for a possible one, 3 for none.
func (r race) outcome(own int) int {
	votes, times := r.votes, r.times
	most := votes[own] + r.left
	above := 0
	needs := []int{}

	for other := range votes {
		if other == own {
			continue
		}
		if votes[other] > most || votes[other] == most && (r.left > 0 || times[other] < times[own]) {
			above++
		}

		gap := votes[own] - votes[other]

		if gap < 0 || gap == 0 && times[other] < times[own] {
			needs = append(needs, 0)
		} else {
			needs = append(needs, gap+1)
		}
	}
	if most == 0 || above >= r.seats {
		return 3
	}
	if votes[own] == 0 {
		return 2
	}

	slices.Sort(needs)
	rest, passed := r.left, 0

	for passed < len(needs) && needs[passed] <= rest {
		rest -= needs[passed]
		passed++
	}
	if passed >= r.seats {
		return 2
	}

	return 1
}

func main() {
	numbers := shared.ReadInts()
	count, seats, citizens, voted := numbers[0], numbers[1], numbers[2], numbers[3]
	own := race{make([]int, count), make([]int, count), seats, citizens - voted}

	for time, candidate := range shared.ReadInts() {
		own.votes[candidate-1]++
		own.times[candidate-1] = time
	}

	for candidate := range count {
		fmt.Print(own.outcome(candidate), " ")
	}
}
