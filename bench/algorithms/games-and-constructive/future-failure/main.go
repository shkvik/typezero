package main

import (
	"algorithms/shared"
	"fmt"
	"math/bits"
)

// losing gives the orders of letters where the first player loses: the counts of the letters split the bits of the
// length.
func losing(length, letters, modulo int) int {
	factorials := shared.NewFactorials(length, modulo)
	units := []int{}

	for bit := 1; bit <= length; bit *= 2 {
		if length&bit != 0 {
			units = append(units, bit)
		}
	}

	count := len(units)
	inverses := make([]int, count+1)

	for index := range inverses {
		inverses[index] = shared.Power(index, modulo-2, modulo)
	}

	// The sums over the parts of each set of bits, by the size of the part.
	cells := make([][]int, 1<<count)

	for mask := range cells {
		value := 0

		for index, unit := range units {
			if mask>>index&1 == 1 {
				value += unit
			}
		}

		cells[mask] = make([]int, count+1)
		cells[mask][bits.OnesCount(uint(mask))] = shared.Power(factorials.Of(value), modulo-2, modulo)
	}

	for bit := 1; bit < len(cells); bit *= 2 {
		for mask, row := range cells {
			if mask&bit == 0 {
				continue
			}

			for rank, own := range cells[mask^bit] {
				row[rank] = (row[rank] + own) % modulo
			}
		}
	}

	total := 0

	for mask, row := range cells {
		// The power of a polynomial, each coefficient from the ones before it.
		own := []int{1}

		for rank := 1; rank <= count; rank++ {
			sum := 0

			for part := 1; part <= rank; part++ {
				factor := letters*part - (rank - part)
				sum = (sum + factor*(row[part]*own[rank-part]%modulo)) % modulo
			}

			own = append(own, (sum+modulo)%modulo*inverses[rank]%modulo)
		}
		if (count-bits.OnesCount(uint(mask)))%2 == 0 {
			total += own[count]
		} else {
			total += modulo - own[count]
		}
	}

	return total % modulo * factorials.Of(length) % modulo
}

func main() {
	length, letters, modulo := shared.ReadTriple()
	all := shared.Power(letters, length, modulo)

	if length%2 == 0 {
		all = (all - losing(length, letters, modulo) + modulo) % modulo
	}

	fmt.Println(all)
}
