package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

type tree struct {
	numbers, factors []int
	primes           int
}

func factorsIn(rest int) int {
	count := 0

	for factor := 2; factor*factor <= rest; factor++ {
		for rest%factor == 0 {
			rest /= factor
			count++
		}
	}
	if rest > 1 {
		count++
	}

	return count
}

// smallest puts each number under one of the larger ones or on the top; left is what is not used yet in each.
func (t *tree) smallest(index int, left []int, tops, leaves int) int {
	if index == len(t.numbers) {
		if tops > 1 {
			leaves++
		}

		return index - t.primes + leaves
	}

	number := t.numbers[index]
	left = append(left, number)
	best := t.smallest(index+1, left, tops+1, leaves+t.factors[index])

	for place := range index {
		if left[place]%number == 0 {
			left[place] /= number
			best = min(best, t.smallest(index+1, left, tops, leaves))
			left[place] *= number
		}
	}

	return best
}

func main() {
	shared.ReadInt()
	numbers := shared.ReadInts()
	slices.Sort(numbers)
	slices.Reverse(numbers)
	all := &tree{numbers: numbers}

	for _, number := range numbers {
		count := factorsIn(number)
		all.factors = append(all.factors, count)

		if count == 1 {
			all.primes++
		}
	}

	fmt.Println(all.smallest(0, nil, 0, 0))
}
