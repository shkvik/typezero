package main

import (
	"algorithms/shared"
	"fmt"
)

const free = -1

// strings counts the ways to fill the free beads so that the row is above neither its turned nor its inverted form.
func strings(beads []int) int {
	size := len(beads)
	ways := [4]int{1, 1, 1, 1}

	for place := (size - 1) / 2; place >= 0; place-- {
		other := size - 1 - place
		next := [4]int{}

		for state := range next {
			for pair := range 4 {
				left, right := pair/2, pair%2
				less, turned := state/2, state%2
				isFree := (beads[place] == free || beads[place] == left) && (beads[other] == free || beads[other] == right)
				isRight := (less == 1 || left <= right) && (turned == 1 || left <= 1-right)

				if !isFree || !isRight || place == other && left != right {
					continue
				}
				if left < right {
					less = 1
				}
				if left < 1-right {
					turned = 1
				}

				next[state] += ways[less*2+turned]
			}
		}

		ways = next
	}

	return ways[0]
}

func main() {
	size, index := shared.ReadPair()
	beads := make([]int, size)

	for place := range beads {
		beads[place] = free
	}

	rank := index + 1
	beads[0] = 0

	if strings(beads) < rank {
		fmt.Println(-1)

		return
	}

	for place := 1; place < size; place++ {
		beads[place] = 0
		own := strings(beads)

		if own < rank {
			rank -= own
			beads[place] = 1
		}
	}

	for _, bead := range beads {
		fmt.Print(bead)
	}

	fmt.Println()
}
