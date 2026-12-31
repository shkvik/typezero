package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func main() {
	size := shared.ReadInt()
	share := shared.Power(100, modulo-2, modulo)
	masks := 1 << size
	// For each place the sets that do not have it and are not whole with it.
	without := make([]uint64, size)

	for set := range masks - 1 {
		for place := range size {
			if set>>place&1 == 0 && set|1<<place != masks-1 {
				without[place] |= 1 << set
			}
		}
	}

	states := map[uint64]int{1: 1}
	answer := 0

	for row := range size {
		chances := shared.ReadInts()
		next := map[uint64]int{}

		for state, chance := range states {
			for edges := range masks {
				own, goal, isWhole := chance, uint64(0), false

				for place, percent := range chances {
					if edges>>place&1 == 0 {
						own = own * ((100 - percent) * share % modulo) % modulo
						continue
					}

					own = own * (percent * share % modulo) % modulo
					goal |= state & without[place] << (1 << place)
					isWhole = isWhole || state>>(masks-1-1<<place)&1 == 1
				}
				if row == size-1 {
					if isWhole {
						answer = (answer + own) % modulo
					}
				} else if own != 0 && goal != 0 {
					next[goal] = (next[goal] + own) % modulo
				}
			}
		}

		states = next
	}

	fmt.Println(answer)
}
