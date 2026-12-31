package main

import (
	"algorithms/shared"
	"bufio"
	"fmt"
	"os"
	"slices"
	"strings"
)

const modulo = 998_244_353
const leafSize = 32

// block is what a block of places does with the numbers that come from the blocks after it.
type block struct {
	factor, outer, slope, sum, known []int
}

type solver struct {
	degree, size int
	series       *shared.Series
	factorials   *shared.Factorials
	inverses     []int
}

func signed(value, index int) int {
	if index%2 == 0 {
		return value
	}

	return modulo - value
}

func (s *solver) weights() []int {
	log := make([]int, s.size)

	for index := range log {
		log[index] = signed(s.inverses[index+1], index)
	}

	result := s.series.Power(log, -s.degree-1, s.size)
	last := 0

	for index, value := range result {
		last = (value - last + modulo) % modulo
		result[index] = last
	}

	return result
}

func stepped(list []int, place, share int) []int {
	result := make([]int, len(list)+1)
	still := place * share % modulo

	for index, value := range list {
		result[index] = (result[index] + modulo - value*still%modulo) % modulo
		result[index+1] = (result[index+1] + modulo - value*share%modulo) % modulo
	}

	return result
}

func (s *solver) leaf(from, length int, weight []int) block {
	own := block{factor: []int{1}, outer: []int{0}, slope: []int{0}, sum: []int{0}}

	for done := range length {
		place := from + length - 1 - done
		share := s.inverses[place+1]
		value := shared.At(weight, s.degree-place)
		own.factor = stepped(own.factor, place, share)
		own.outer = stepped(own.outer, place, share)
		own.slope = stepped(own.slope, place, share)
		own.sum = stepped(own.sum, place, share)
		own.outer[done+1] += done + 2
		own.slope[done+1]++
		own.sum[0] += value

		for index, before := range own.known {
			own.sum[index+1] = (own.sum[index+1] + (index+2)*before) % modulo
		}

		own.known = slices.Insert(own.known, 0, value)
	}

	return own
}

func (s *solver) joined(first, second block, half int) block {
	spectrum := func(list []int) []int { return s.series.Spectrum(list, 2*half) }
	factorSpectrum := spectrum(first.factor)
	turned := make([]int, half)

	for index, value := range second.known {
		turned[index] = value * index % modulo
	}

	own := block{known: append(first.known, second.known...)}
	own.factor = s.series.Joined(factorSpectrum, spectrum(second.factor))
	own.outer = s.series.Joined(factorSpectrum, spectrum(second.outer))
	own.slope = s.series.Joined(factorSpectrum, spectrum(second.slope))
	straight := s.series.Joined(factorSpectrum, spectrum(second.sum))
	inner := s.series.Joined(spectrum(first.outer), spectrum(second.known))
	last := s.series.Joined(spectrum(first.slope), spectrum(turned))
	own.sum = s.series.Sum(s.series.Sum(straight, inner), last)

	for _, list := range [][]int{own.factor, own.outer, own.slope, own.sum} {
		s.series.Restore(list)
	}

	// The highest coefficient of each product came to the place of the lowest one.
	top := first.factor[half] * second.factor[half] % modulo
	own.factor[0] = (own.factor[0] - top + modulo) % modulo
	own.factor = append(own.factor, top)
	own.outer = append(own.outer, own.outer[0])
	own.slope = append(own.slope, own.slope[0])
	own.outer[0], own.slope[0] = 0, 0

	for index := 1; index <= half; index++ {
		share := first.slope[index]
		own.outer[index+half] = (own.outer[index+half] + first.outer[index] + half*share) % modulo
		own.slope[index+half] = (own.slope[index+half] + share) % modulo
	}

	for index := range half {
		own.sum[index] = (own.sum[index] + first.sum[index]) % modulo
	}

	return own
}

func (s *solver) block(from, length int, weight []int) block {
	if length <= leafSize {
		return s.leaf(from, length, weight)
	}

	half := length / 2

	return s.joined(s.block(from, half, weight), s.block(from+half, half, weight), half)
}

func (s *solver) plain() []int {
	parts := s.block(0, s.size, s.weights()).sum
	left, right := make([]int, s.degree+1), make([]int, s.degree+1)
	shares := []int{1}

	for index := range left {
		if index > 0 {
			shares = append(shares, shares[index-1]*s.inverses[index]%modulo)
		}

		own := parts[index] * s.factorials.Of(s.degree-index) % modulo
		left[index] = own * s.factorials.Of(s.degree) % modulo
		right[index] = signed(shares[index], index)
	}

	moved := s.series.Product(left, right, s.size)
	result := make([]int, s.degree+1)

	for index := range result {
		result[index] = moved[s.degree-index] * shares[index] % modulo
	}

	return result
}

func main() {
	count, joins := shared.ReadPair()
	own := &solver{degree: count - joins - 1, size: 1, inverses: []int{0, 1}}

	for own.size <= own.degree {
		own.size *= 2
	}

	for index := 2; index <= own.size; index++ {
		own.inverses = append(own.inverses, (modulo-modulo/index)*own.inverses[modulo%index]%modulo)
	}

	own.series = shared.NewSeries(2*own.size, modulo)
	own.factorials = shared.NewFactorials(max(count, own.size), modulo)
	ways := own.factorials.Choose(count-1, joins)
	out := bufio.NewWriter(os.Stdout)
	defer out.Flush()
	fmt.Fprint(out, strings.Repeat("0 ", joins))

	for _, value := range own.plain() {
		fmt.Fprint(out, value*ways%modulo, " ")
	}
}
