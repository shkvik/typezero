package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 998_244_353

type solver struct {
	size, limit int
	// signs are the ones between the neighbours, from the first place on.
	signs      string
	factorials *shared.Factorials
	shares     []int
}

func inverseOf(value int) int {
	return shared.Power(value, modulo-2, modulo)
}

func (s *solver) isFree(place int, sign byte) bool {
	return place < 1 || place > s.limit || s.signs[place] == sign
}

// hills gives the orders of a part that begins at a place and has only one top, by the length.
func (s *solver) hills(from int) []int {
	peak := from

	for peak <= s.limit && s.signs[peak] == '<' {
		peak++
	}

	end := peak

	for end <= s.limit && s.signs[end] == '>' {
		end++
	}

	rise := peak - from
	counts, sum := []int{1}, 1

	for place := from; place <= s.size; place++ {
		steps := place - from

		switch {
		case steps <= rise:
			counts = append(counts, 1)
		case peak > s.limit:
			sum = (2*sum + s.factorials.Choose(steps-1, rise-1)) % modulo
			counts = append(counts, sum)
		case min(place-1, s.limit) >= end:
			counts = append(counts, 0)
		default:
			counts = append(counts, s.factorials.Choose(steps, rise))
		}
	}

	return counts
}

func (s *solver) permutations() int {
	size, limit, least := s.size, s.limit, s.limit+1
	whole := 1

	for whole < size+2 {
		whole *= 2
	}

	series := shared.NewSeries(2*whole, modulo)
	both, two := []int{0, 1}, 1

	for index := 1; index < size; index++ {
		both = append(both, two*s.shares[index+1]%modulo)
		two = two * 2 % modulo
	}

	single := series.Exponent(both, whole)
	inner := make([][]int, least+1)

	for place := range inner {
		inner[place] = s.hills(place + 1)
	}

	weight := func(place, length int) int { return inner[place][length] * s.shares[length] % modulo }
	known := make([]int, least+1)
	known[0] = 1

	for last := 1; last <= min(least, size); last++ {
		sum := 0

		for place := 1; place <= last; place++ {
			if s.isFree(place-1, '>') && (place == last || s.isFree(place, '<')) {
				sum = (sum + known[place-1]*weight(place, last-place)) % modulo
			}
		}

		known[last] = sum * inverseOf(last) % modulo
	}

	later := make([]int, size+1)
	later[limit] = known[least] * least % modulo

	for place := 1; place <= least; place++ {
		if !s.isFree(place-1, '>') || !s.isFree(place, '<') {
			continue
		}

		for last := least + 1; last <= size; last++ {
			later[last-1] = (later[last-1] + known[place-1]*weight(place, last-place)) % modulo
		}
	}

	ratio := series.Product(later, series.Inverse(single, whole), whole)
	grown := make([]int, size+1)

	for index := 1; index <= size; index++ {
		grown[index] = ratio[index-1] * inverseOf(index) % modulo
	}

	left := series.Product(single, grown, whole)
	copy(left, known[:least])
	right := make([]int, size+1)

	for place := limit; place <= size; place++ {
		right[place] = single[size-place]
	}

	for place := limit - 1; place >= 1; place-- {
		sum := 0

		for next := place + 1; next <= size; next++ {
			if (next == place+1 || s.isFree(next-1, '>')) && s.isFree(next, '<') {
				sum = (sum + weight(place, next-place-1)*right[next]) % modulo
			}
		}

		right[place] = sum * inverseOf(size-place) % modulo
	}

	total := 0

	for place := 1; place <= size; place++ {
		if s.isFree(place-1, '>') && (place == size || s.isFree(place, '<')) {
			total = (total + left[place-1]*right[place]) % modulo
		}
	}

	return total * s.factorials.Of(size-1) % modulo
}

func main() {
	size, limit := shared.ReadPair()
	own := &solver{size: size, limit: limit, signs: " " + shared.ReadText(), shares: []int{1}}
	own.factorials = shared.NewFactorials(size+1, modulo)

	for index := 1; index <= size+1; index++ {
		own.shares = append(own.shares, own.shares[index-1]*inverseOf(index)%modulo)
	}

	fmt.Println(own.permutations())
}
