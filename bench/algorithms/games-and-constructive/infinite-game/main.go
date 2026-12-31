package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 998_244_353

// tuple says where each state of a game goes after a text; a game ends in the state 0.
type tuple [4]int

// player has the moves of the states after a win, the change of the lead and the letter where it can not be.
type player struct {
	moves tuple
	sign  int
	other rune
}

// cycleOf gives the states that repeat, if the text moves each state as the tuple says.
func cycleOf(own tuple) int {
	state := own[own[own[own[0]]]]
	mask := 0

	for mask>>state&1 == 0 {
		mask |= 1 << state
		state = own[state]
	}

	return mask
}

func main() {
	text := shared.ReadText()
	middle := 2*len(text) + 4
	players := []player{{tuple{1, 0, 3, 0}, 1, 'b'}, {tuple{2, 3, 0, 0}, -1, 'a'}}
	var answers [3]int

	for cycle := 1; cycle < 16; cycle++ {
		// The ways by the tuple and by the lead of Alice in the games that start from the states of the cycle.
		ways := map[tuple][]int{{0, 1, 2, 3}: make([]int, 2*middle+1)}
		ways[tuple{0, 1, 2, 3}][middle] = 1

		for _, letter := range text {
			next := map[tuple][]int{}

			for own, counts := range ways {
				for _, winner := range players {
					if letter == winner.other {
						continue
					}

					moved, gain := tuple{}, 0

					for start, state := range own {
						moved[start] = winner.moves[state]

						if moved[start] == 0 && cycle>>start&1 == 1 {
							gain += winner.sign
						}
					}
					if next[moved] == nil {
						next[moved] = make([]int, 2*middle+1)
					}

					row := next[moved]

					for place, count := range counts {
						if count != 0 {
							row[place+gain] = (row[place+gain] + count) % modulo
						}
					}
				}
			}

			ways = next
		}

		for own, counts := range ways {
			if cycleOf(own) == cycle {
				answers[0] = (answers[0] + shared.Sum(counts[middle+1:])) % modulo
				answers[1] = (answers[1] + counts[middle]) % modulo
				answers[2] = (answers[2] + shared.Sum(counts[:middle])) % modulo
			}
		}
	}

	for _, answer := range answers {
		fmt.Println(answer)
	}
}
