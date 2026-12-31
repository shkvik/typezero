package main

import (
	"algorithms/shared"
	"fmt"
)

const width = 27

type search struct {
	cubes          []int
	stickers, goal int
	// counts are the ways of the first half by the sum and the number of stickers.
	counts map[int]*[width]int
}

func (s *search) factorial(value int) int {
	if value > 18 {
		return s.goal + 1
	}

	product := 1

	for factor := 2; factor <= value; factor++ {
		product *= factor
	}

	return product
}

func (s *search) collect(index, sum, used int) {
	if sum > s.goal || used > s.stickers {
		return
	}
	if index == len(s.cubes)/2 {
		if s.counts[sum] == nil {
			s.counts[sum] = new([width]int)
		}

		s.counts[sum][used]++

		return
	}

	own := s.cubes[index]
	s.collect(index+1, sum, used)
	s.collect(index+1, sum+own, used)
	s.collect(index+1, sum+s.factorial(own), used+1)
}

func (s *search) found(index, sum, used int) int {
	if sum > s.goal || used > s.stickers {
		return 0
	}
	if index == len(s.cubes) {
		if ways := s.counts[s.goal-sum]; ways != nil {
			return ways[s.stickers-used]
		}

		return 0
	}

	own := s.cubes[index]

	return s.found(index+1, sum, used) + s.found(index+1, sum+own, used) +
		s.found(index+1, sum+s.factorial(own), used+1)
}

func main() {
	_, stickers, goal := shared.ReadTriple()
	own := search{shared.ReadInts(), stickers, goal, map[int]*[width]int{}}
	own.collect(0, 0, 0)

	for _, ways := range own.counts {
		for used := 1; used < width; used++ {
			ways[used] += ways[used-1]
		}
	}

	fmt.Println(own.found(len(own.cubes)/2, 0, 0))
}
