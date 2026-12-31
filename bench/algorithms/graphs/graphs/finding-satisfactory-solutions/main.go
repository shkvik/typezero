package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

// kind is a length of cycles and how many cycles have it.
type kind struct {
	length, count int
}

func cyclesOf(items []int) []kind {
	counts := make([]int, len(items)+1)
	visited := make([]bool, len(items))

	for agent := range items {
		length := 0

		for own := agent; !visited[own]; own = items[own] - 1 {
			visited[own] = true
			length++
		}

		counts[length]++
	}

	kinds := []kind{}

	for length, count := range counts {
		if length > 0 && count > 0 {
			kinds = append(kinds, kind{length, count})
		}
	}

	return kinds
}

// countsOf tells how many cycles of each length the state has.
func countsOf(kinds []kind, state int) []int {
	counts := []int{}

	for _, own := range kinds {
		counts = append(counts, state%(own.count+1))
		state /= own.count + 1
	}

	return counts
}

func main() {
	agents := shared.ReadInt()
	kinds := cyclesOf(shared.ReadInts())
	factorials := shared.NewFactorials(agents, modulo)
	states := 1

	for _, own := range kinds {
		states *= own.count + 1
	}

	weights := make([]int, agents+1)

	for near := range weights {
		for better := range min(near, agents-1) + 1 {
			orders := factorials.Of(better) * factorials.Of(agents-1-better) % modulo
			weights[near] = (weights[near] + factorials.Choose(near, better)*orders) % modulo
		}
	}

	all := make([][]int, states)

	for state := range all {
		all[state] = countsOf(kinds, state)
	}

	ways := []int{1}

	for state := 1; state < states; state++ {
		own := all[state]
		sum := 0

		for part := 1; part <= state; part++ {
			taken := all[part]
			chosen, cycles, size, rest := 1, 0, 0, 0

			for index, one := range kinds {
				// There are 0 ways to take more cycles than the state has.
				chosen = chosen * factorials.Choose(own[index], taken[index]) % modulo
				cycles += taken[index]
				size += taken[index] * one.length
				rest += (own[index] - taken[index]) * one.length
			}
			if chosen == 0 {
				continue
			}

			free := shared.Power(weights[rest], size, modulo)
			term := chosen * free % modulo * ways[state-part] % modulo

			if cycles%2 == 1 {
				sum += term
			} else {
				sum += modulo - term
			}
		}

		ways = append(ways, sum%modulo)
	}

	fmt.Println(ways[states-1])
}
