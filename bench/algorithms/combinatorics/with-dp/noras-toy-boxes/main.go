package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

const modulo = 1_000_000_007

func divides(one, other int) bool {
	return one != other && other%one == 0
}

func component(labels []int, start int) []int {
	found := []int{start}

	for head := 0; head < len(found); head++ {
		for _, other := range labels {
			isLinked := divides(found[head], other) || divides(other, found[head])

			if isLinked && !slices.Contains(found, other) {
				found = append(found, other)
			}
		}
	}

	return found
}

// piles gives the orders to put all the boxes into piles; a mask has the sources that a box can go to.
func piles(masks []int, sources int) int {
	full, size := 1<<sources-1, len(masks)
	ways := make([][]int, full+1)

	for seen := range ways {
		ways[seen] = make([]int, size+1)
	}

	for _, mask := range masks {
		ways[mask][1]++
	}

	for seen := 1; seen <= full; seen++ {
		inside, outside := 0, []int{}

		for _, mask := range masks {
			if mask&seen == mask {
				inside++
			} else if mask&seen != 0 {
				outside = append(outside, mask)
			}
		}

		for taken := 1; taken < size; taken++ {
			count := ways[seen][taken] % modulo

			if count == 0 {
				continue
			}
			if inside > taken {
				ways[seen][taken+1] += count * (inside - taken) % modulo
			}

			for _, mask := range outside {
				ways[seen|mask][taken+1] += count
			}
		}
	}

	return ways[full][size] % modulo
}

func main() {
	shared.ReadInt()
	labels := shared.ReadInts()
	factorials := shared.NewFactorials(100, modulo)
	visited := map[int]bool{}
	total, answer := 0, 1

	for _, label := range labels {
		if visited[label] {
			continue
		}

		boxes := component(labels, label)
		sources, masks := []int{}, []int{}
		isSource := func(box int) bool {
			return !slices.ContainsFunc(boxes, func(other int) bool { return divides(other, box) })
		}

		for _, box := range boxes {
			visited[box] = true

			if isSource(box) {
				sources = append(sources, box)
			}
		}

		for _, box := range boxes {
			mask := 0

			for index, source := range sources {
				if divides(source, box) {
					mask |= 1 << index
				}
			}
			if mask > 0 {
				masks = append(masks, mask)
			}
		}
		if len(masks) < 2 {
			continue
		}

		moves := len(masks) - 1
		total += moves
		answer = answer * piles(masks, len(sources)) % modulo * factorials.Choose(total, moves) % modulo
	}

	fmt.Println(answer)
}
