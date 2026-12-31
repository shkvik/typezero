package main

import (
	"algorithms/shared"
	"fmt"
	"math/bits"
)

type search struct {
	near    []int
	letters int
	// The vertices that stand at the same distance from the ends of the path.
	pairs [][2]int
	good  map[int]bool
	total int
}

func (s *search) linked(one, other int) bool {
	return s.near[one]>>other&1 == 1
}

func (s *search) split(free int) {
	if free == 0 {
		if s.isWalkable() {
			s.merge(0, 0, 0, 1)
		}

		return
	}

	left := bits.TrailingZeros(uint(free))

	for right := left + 1; right < len(s.near); right++ {
		if free>>right&1 == 1 {
			s.pairs = append(s.pairs, [2]int{left, right})
			s.split(free ^ 1<<left ^ 1<<right)
			s.pairs = s.pairs[:len(s.pairs)-1]
		}
	}
}

// links gives the pairs that can stand next to this one.
func (s *search) links(pair [2]int) int {
	result := 0

	for index, other := range s.pairs {
		straight := s.linked(pair[0], other[0]) && s.linked(pair[1], other[1])
		across := s.linked(pair[0], other[1]) && s.linked(pair[1], other[0])

		if straight || across {
			result |= 1 << index
		}
	}

	return result
}

func (s *search) isWalkable() bool {
	all := 1 << len(s.pairs)
	ends := make([]int, all)
	links := make([]int, len(s.pairs))

	for index, pair := range s.pairs {
		links[index] = s.links(pair)

		if s.linked(pair[0], pair[1]) {
			ends[1<<index] = 1 << index
		}
	}

	for mask := 1; mask < all; mask++ {
		next := 0

		for index, link := range links {
			if ends[mask]>>index&1 == 1 {
				next |= link
			}
		}

		for index := range links {
			if (next&^mask)>>index&1 == 1 {
				ends[mask|1<<index] |= 1 << index
			}
		}
	}

	return ends[all-1] != 0
}

// merge gives letters to the pairs: some of the known ones or a new one.
func (s *search) merge(pair, classes, code, ways int) {
	if pair == len(s.pairs) {
		if !s.good[code] {
			s.good[code] = true
			s.total += ways
		}

		return
	}

	left, right := 3*s.pairs[pair][0], 3*s.pairs[pair][1]

	for kind := range classes + 1 {
		next := code | kind<<left | kind<<right

		if kind < classes {
			s.merge(pair+1, classes, next, ways)
		} else if classes < s.letters {
			s.merge(pair+1, classes+1, next, ways*(s.letters-classes))
		}
	}
}

func main() {
	size, edges, letters := shared.ReadTriple()
	all := &search{near: make([]int, size), letters: letters, good: map[int]bool{}}

	for range edges {
		from, to := shared.ReadPair()
		all.near[from-1] |= 1 << (to - 1)
		all.near[to-1] |= 1 << (from - 1)
	}

	all.split(1<<size - 1)
	fmt.Println(all.total)
}
