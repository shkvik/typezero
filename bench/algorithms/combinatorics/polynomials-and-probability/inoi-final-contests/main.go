package main

import (
	"algorithms/shared"
	"fmt"
)

type contest struct {
	seats, people, modulo int
	choices               [][]int
	// ways and sums are the ways to fill a block of seats and the sums of the steps over them.
	ways, sums []int
}

func newContest(seats, people, modulo int) *contest {
	choices := make([][]int, people+1)

	for all := range choices {
		choices[all] = make([]int, people+1)
		choices[all][0] = 1

		for taken := 1; taken <= all; taken++ {
			choices[all][taken] = (choices[all-1][taken-1] + choices[all-1][taken]) % modulo
		}
	}

	return &contest{seats, people, modulo, choices, []int{1}, []int{0}}
}

func (c *contest) fillBlocks() {
	for size := 1; size <= c.people; size++ {
		sum := 0

		for left := range size {
			right := size - 1 - left
			both := c.ways[left] * c.ways[right] % c.modulo
			old := (c.sums[left]*c.ways[right] + c.ways[left]*c.sums[right]) % c.modulo
			walked := (left*(left+1) + right*(right+1)) / 2
			here := (old*(size+1) + both*walked) % c.modulo
			sum = (sum + here*c.choices[size-1][left]) % c.modulo
		}

		free := shared.Power(size+1, size-1, c.modulo)
		c.ways = append(c.ways, free*shared.Power(2, size, c.modulo)%c.modulo)
		c.sums = append(c.sums, sum)
	}
}

func (c *contest) joinBlocks() int {
	ways, sums := make([]int, c.people+1), make([]int, c.people+1)
	ways[0] = 1

	for range c.seats - c.people + 1 {
		nextWays, nextSums := make([]int, c.people+1), make([]int, c.people+1)

		for total := range nextWays {
			way, sum := 0, 0

			for size := 0; size <= total; size++ {
				chosen := c.choices[total][size]
				before := ways[total-size] * chosen % c.modulo
				beforeSum := sums[total-size] * chosen % c.modulo
				way = (way + before*c.ways[size]) % c.modulo
				sum = (sum + beforeSum*c.ways[size]%c.modulo + before*c.sums[size]%c.modulo) % c.modulo
			}

			nextWays[total], nextSums[total] = way, sum
		}

		ways, sums = nextWays, nextSums
	}

	return sums[c.people]
}

func main() {
	own := newContest(shared.ReadTriple())
	own.fillBlocks()
	fmt.Println(own.joinBlocks())
}
