package main

import (
	"algorithms/shared"
	"fmt"
)

const far = 40_000_000_000_000_000

type node struct {
	x, y int
}

func distance(one, other node) int {
	return shared.Abs(one.x-other.x) + shared.Abs(one.y-other.y)
}

func main() {
	numbers := shared.ReadInts()
	x, y, time := shared.ReadTriple()
	start, nodes := node{x, y}, []node{}

	for now := (node{numbers[0], numbers[1]}); now.x <= far && now.y <= far; {
		nodes = append(nodes, now)
		now = node{now.x*numbers[2] + numbers[4], now.y*numbers[3] + numbers[5]}
	}

	best := 0

	for index, from := range nodes {
		for count, to := range nodes[index:] {
			if min(distance(start, from), distance(start, to))+distance(from, to) <= time {
				best = max(best, count+1)
			}
		}
	}

	fmt.Println(best)
}
