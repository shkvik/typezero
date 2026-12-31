package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func main() {
	size, values, most := shared.ReadTriple()
	choose := make([][]int, size+1)

	for row := range choose {
		choose[row] = make([]int, size+1)
		choose[row][0] = 1

		for taken := 1; taken <= row; taken++ {
			choose[row][taken] = min(most+1, choose[row-1][taken-1]+choose[row-1][taken])
		}
	}

	slotsMost := size/2 + 1
	newWays := func() [][][]int {
		ways := make([][][]int, size+1)

		for used := range ways {
			ways[used] = make([][]int, slotsMost+1)

			for slots := range ways[used] {
				ways[used][slots] = make([]int, most+1)
			}
		}

		return ways
	}

	// The ways by the numbers that are used, by the free places between them and by the number of arrangements.
	ways := newWays()

	for count := 1; 2*count <= size; count++ {
		ways[count][count][1] = 1
	}

	total, isEmpty := 0, false

	for level := 1; level < values && !isEmpty; level++ {
		next := newWays()
		isEmpty = true

		for used := 1; used <= size; used++ {
			for slots := 1; slots <= min(slotsMost, size-used); slots++ {
				for orders, count := range ways[used][slots] {
					if count == 0 {
						continue
					}

					for added := slots; used+added <= size; added++ {
						product, left := orders*choose[added-1][slots-1], added-slots

						if product > most || left > slotsMost {
							break
						}
						if left == 0 {
							total = (total + count*(values-level)) % modulo
							continue
						}

						cell := &next[used+added][left][product]
						*cell = (*cell + count) % modulo
						isEmpty = false
					}
				}
			}
		}

		ways = next
	}

	fmt.Println(total)
}
