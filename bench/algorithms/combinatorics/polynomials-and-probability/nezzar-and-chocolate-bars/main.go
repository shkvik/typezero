package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 998_244_353

// term has the part with the whole power of the bar and the part with a power less by one.
type term struct {
	own, less int
}

func inverseOf(value int) int {
	return shared.Power(value, modulo-2, modulo)
}

func termsOf(bar, longest, inverseTotal int, factorials *shared.Factorials) []term {
	terms := []term{{1, 0}}

	for cuts := 1; bar-cuts*longest > 0; cuts++ {
		weight := (bar - cuts*longest) * inverseTotal % modulo
		near := shared.Power(weight, cuts-1, modulo)

		if cuts%2 == 1 {
			near = modulo - near
		}

		terms = append(terms, term{
			own:  near * weight % modulo * inverseOf(factorials.Of(cuts)) % modulo,
			less: near * inverseOf(factorials.Of(cuts-1)) % modulo,
		})
	}

	return terms
}

func newTable(rows, columns int) [][]int {
	table := make([][]int, rows)

	for row := range table {
		table[row] = make([]int, columns)
	}

	return table
}

func main() {
	_, longest := shared.ReadPair()
	bars := shared.ReadInts()
	total := shared.Sum(bars)
	factorials := shared.NewFactorials(total/longest+2, modulo)
	inverseTotal := inverseOf(total)
	width := len(bars) + 1
	sums := newTable(1, width)
	sums[0][0] = 1

	for _, bar := range bars {
		terms := termsOf(bar, longest, inverseTotal, factorials)
		next := newTable(len(sums)+len(terms)-1, width)

		for cuts, row := range sums {
			for lower, value := range row {
				if value == 0 {
					continue
				}

				for more, own := range terms {
					goal := next[cuts+more]
					goal[lower] = (goal[lower] + value*own.own) % modulo

					if lower+1 < width {
						goal[lower+1] = (goal[lower+1] + value*own.less) % modulo
					}
				}
			}
		}

		sums = next
	}

	expected := 0

	for cuts := 1; cuts < len(sums); cuts++ {
		inverse := inverseOf(cuts * longest % modulo * inverseTotal % modulo)

		for lower := 0; lower < min(width, cuts+1); lower++ {
			degree := cuts - lower
			scale := factorials.Of(degree) * shared.Power(inverse, degree+1, modulo) % modulo
			expected = (expected + sums[cuts][lower]*scale) % modulo
		}
	}

	fmt.Println((modulo - expected) % modulo)
}
