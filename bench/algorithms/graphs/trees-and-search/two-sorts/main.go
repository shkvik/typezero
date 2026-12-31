package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
	"strconv"
)

const (
	inner = 998_244_353
	outer = 1_000_000_007
	block = 1_000_000
)

// span is numbers of one length: how many digits the longest numbers that stand before them have.
type span struct {
	tens               []int
	length, most, base int
}

func near(value int) int {
	return (value%inner + inner) % inner
}

// slope is the place in the order of texts without the value, up to a constant.
func (s *span) slope(value int) int {
	sum, rest := -value, value

	for range s.length {
		sum += rest
		rest /= 10
	}

	for other := s.length + 1; other <= s.most; other++ {
		sum += value * s.tens[other-s.length]
	}

	return sum
}

func (s *span) direct(from, to int) int {
	sum := 0

	for value := from; value <= to; value++ {
		sum += near(s.slope(value) + s.base)
	}

	return sum % outer
}

func (s *span) sum(from, to int) int {
	first, end := (from+block-1)/block, (to+1)/block

	if first >= end {
		return s.direct(from, to)
	}

	list := make([]int, block)
	all := 0

	for value := range list {
		list[value] = near(s.slope(value))
		all += list[value]
	}

	slices.Sort(list)
	total := s.direct(from, first*block-1) + s.direct(end*block, to)

	for index := first; index < end; index++ {
		own := near(s.slope(index*block) + s.base)
		place, _ := slices.BinarySearch(list, inner-own)
		total = (total + own*block + all%outer - (block-place)*inner%outer) % outer
	}

	return total
}

func main() {
	last := shared.ReadInt()
	digits := len(strconv.Itoa(last))
	tens := []int{1}

	for index := range 13 {
		tens = append(tens, tens[index]*10)
	}

	total := 0

	for length := 1; length <= digits; length++ {
		from, to := tens[length-1], min(last, tens[length]-1)
		base := length - shared.Sum(tens[:digits])
		low := &span{tens, length, digits, base}

		if length == digits {
			total += low.sum(from, to)
			continue
		}

		middle := (last + 1) / tens[digits-length]
		high := &span{tens, length, digits - 1, base + last + 1}
		total += low.sum(from, min(to, middle)) + high.sum(max(from, middle+1), to)
	}

	fmt.Println((total%outer + outer) % outer)
}
