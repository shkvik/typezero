package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	count := shared.ReadInt()
	amounts := map[int]int{}

	for _, mass := range shared.ReadInts() {
		amounts[mass]++
	}
	if len(amounts) <= 2 {
		fmt.Println(count)

		return
	}

	// The sets of so many weights with such a sum; two are the same as many.
	most := 100 * count
	ways := make([][]int, count+1)

	for taken := range ways {
		ways[taken] = make([]int, most+1)
	}

	ways[0][0] = 1

	for mass, amount := range amounts {
		for taken := count; taken >= 1; taken-- {
			for sum := most; sum >= mass; sum-- {
				total := ways[taken][sum]

				for same := 1; same <= min(amount, taken) && same*mass <= sum && total < 2; same++ {
					total += ways[taken-same][sum-same*mass]
				}

				ways[taken][sum] = min(2, total)
			}
		}
	}

	best := 0

	for mass, amount := range amounts {
		for taken := 1; taken <= amount; taken++ {
			if ways[taken][taken*mass] == 1 {
				best = max(best, taken)
			}
		}
	}

	fmt.Println(best)
}
