package main

import (
	"algorithms/shared"
	"bufio"
	"fmt"
	"math/bits"
	"os"
	"slices"
)

// splits takes all the sums and products modulo 2^64.
type splits struct {
	men int
	// groups have for each length of a line and each set of men the lines of men who know their neighbours, inside of
	// the set.
	groups [][]int
	totals map[string]int
}

// split goes over all the ways to split the men into lines, the lengths in order.
func (s *splits) split(parts, product []int, rest, least int) {
	sum := 0

	for mask, own := range product {
		value := own * s.groups[rest][mask]

		if (s.men-bits.OnesCount(uint(mask)))%2 == 0 {
			sum += value
		} else {
			sum -= value
		}
	}

	s.totals[fmt.Sprint(append(parts, rest))] = sum

	for part := least; 2*part <= rest; part++ {
		next := make([]int, len(product))

		for mask, own := range product {
			next[mask] = own * s.groups[part][mask]
		}

		s.split(append(parts, part), next, rest-part, part)
	}
}

func groupsOf(knows []int) [][]int {
	men := len(knows)
	paths, groups := make([]int, men<<men), make([][]int, men+1)

	for size := range groups {
		groups[size] = make([]int, 1<<men)
	}

	for man := range men {
		paths[(1<<man)*men+man] = 1
	}

	for mask := 1; mask < 1<<men; mask++ {
		size := bits.OnesCount(uint(mask))

		for last := range men {
			count := paths[mask*men+last]

			if count == 0 {
				continue
			}

			groups[size][mask] += count

			for rest := knows[last] &^ mask; rest > 0; rest &= rest - 1 {
				next := bits.TrailingZeros(uint(rest))
				paths[(mask|1<<next)*men+next] += count
			}
		}
	}

	for _, group := range groups {
		for bit := 1; bit < len(group); bit *= 2 {
			for mask := range group {
				if mask&bit != 0 {
					group[mask] += group[mask^bit]
				}
			}
		}
	}

	return groups
}

func main() {
	men := shared.ReadInt()
	knows := make([]int, men)

	for man := range knows {
		for index, bit := range shared.ReadText() {
			if bit == '1' {
				knows[man] |= 1 << index
			}
		}
	}

	own := splits{men, groupsOf(knows), map[string]int{}}
	own.split([]int{}, slices.Repeat([]int{1}, 1<<men), men, 1)
	// The lines where the neighbours of the ones know each other, the others may too.
	answers := make([]int, 1<<(men-1))

	for code := range answers {
		parts, run := []int{}, 1

		for place := range men - 1 {
			if code>>place&1 == 1 {
				run++
			} else {
				parts = append(parts, run)
				run = 1
			}
		}

		parts = append(parts, run)
		slices.Sort(parts)
		answers[code] = own.totals[fmt.Sprint(parts)]
	}

	for bit := 1; bit < len(answers); bit *= 2 {
		for code := range answers {
			if code&bit == 0 {
				answers[code] -= answers[code|bit]
			}
		}
	}

	out := bufio.NewWriter(os.Stdout)
	defer out.Flush()

	for _, answer := range answers {
		fmt.Fprint(out, answer, " ")
	}
}
