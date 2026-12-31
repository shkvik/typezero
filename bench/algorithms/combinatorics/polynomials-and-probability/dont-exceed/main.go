package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
	"strconv"
	"strings"
)

const modulo = 998_244_353
const unit = 1_000_000

func readMicros() int {
	whole, part, _ := strings.Cut(shared.ReadText(), ".")
	micros, _ := strconv.Atoi(whole + (part + "000000")[:6])

	return micros
}

func integral(poly, inverses []int) []int {
	result := []int{0}

	for degree, value := range poly {
		result = append(result, value*inverses[degree+1]%modulo)
	}

	return result
}

func valueAt(poly []int, place int) int {
	value := 0

	for degree := len(poly) - 1; degree >= 0; degree-- {
		value = (value*place + poly[degree]) % modulo
	}

	return value
}

func main() {
	count := shared.ReadInt()
	limits, offsets := []int{}, []int{0}

	for range count {
		limit := readMicros()
		limits, offsets = append(limits, limit), append(offsets, limit%unit)
	}

	slices.Sort(offsets)
	offsets = slices.Compact(offsets)
	parts := len(offsets)
	inverses := []int{0}

	for index := 1; index <= count+2; index++ {
		inverses = append(inverses, shared.Power(index, modulo-2, modulo))
	}

	share := shared.Power(unit, modulo-2, modulo)
	start := func(index int) int { return index/parts*unit + offsets[index%parts] }
	width := func(index int) int { return (start(index+1) - start(index)) * share % modulo }
	// The density of the sum is a polynomial on each of the segments.
	density := make([][]int, count*parts)

	for index := range parts {
		if start(index+1) <= limits[0] {
			density[index] = []int{1}
		}
	}

	for _, limit := range limits[1:] {
		sums, wholes := make([][]int, len(density)), make([]int, len(density))

		for index, poly := range density {
			sums[index] = integral(poly, inverses)
			wholes[index] = valueAt(sums[index], width(index))
		}

		next := make([][]int, len(density))

		for index := range next {
			if start(index+1) > limit {
				continue
			}

			before := []int{}

			if index >= parts {
				before = sums[index-parts]
			}

			result := make([]int, max(len(sums[index]), len(before)))
			copy(result, sums[index])

			for degree, value := range before {
				result[degree] = (result[degree] + modulo - value) % modulo
			}

			for other := max(0, index-parts); other < index; other++ {
				result[0] = (result[0] + wholes[other]) % modulo
			}

			next[index] = result
		}

		density = next
	}

	total := 0

	for index, poly := range density {
		total += valueAt(integral(poly, inverses), width(index))
	}

	fmt.Println(total % modulo)
}
