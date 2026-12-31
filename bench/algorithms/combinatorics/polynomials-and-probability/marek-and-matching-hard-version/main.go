package main

import (
	"algorithms/shared"
	"fmt"
	"math/bits"
)

const modulo = 1_000_000_007

func main() {
	size := shared.ReadInt()
	share := shared.Power(100, modulo-2, modulo)
	places, groups := make([]int, 1<<size), make([][]int, size+1)

	for set := range places {
		count := bits.OnesCount(uint(set))
		places[set] = len(groups[count])
		groups[count] = append(groups[count], set)
	}

	// A state is a set of the sets of columns that can be matched, all of one size.
	states := map[int]int{1: 1}

	for _, group := range groups[:size] {
		weights := []int{1}

		for _, percent := range shared.ReadInts() {
			own, other := percent*share%modulo, (100-percent)*share%modulo

			for index := range len(weights) {
				weights = append(weights, weights[index]*own%modulo)
				weights[index] = weights[index] * other % modulo
			}
		}

		next := map[int]int{}

		for state, chance := range states {
			goals := []int{0}

			for place := range size {
				moved := 0

				for index, set := range group {
					if state>>index&1 == 1 && set>>place&1 == 0 {
						moved |= 1 << places[set|1<<place]
					}
				}

				for index := range len(goals) {
					goals = append(goals, goals[index]|moved)
				}
			}

			for edges, goal := range goals {
				if own := chance * weights[edges] % modulo; own != 0 && goal != 0 {
					next[goal] = (next[goal] + own) % modulo
				}
			}
		}

		states = next
	}

	fmt.Println(states[1])
}
