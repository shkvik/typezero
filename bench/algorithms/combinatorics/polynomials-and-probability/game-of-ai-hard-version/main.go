package main

import (
	"algorithms/shared"
	"bufio"
	"fmt"
	"os"
)

// partsOf gives the power of the equation and its slope, both in the place of a series.
func partsOf(series *shared.Series, root []int, size int) ([]int, []int) {
	grown := series.Exponent(root, size)
	inner := series.Product(root, grown, size)
	left := series.FromOne(inner)
	share := series.Inverse(left, size)
	whole := series.Product(series.Product(root, inner, size), share, size)
	wide := series.Product(root, series.Sum(grown, inner), size)
	first := series.Product(inner, left, size)
	both := series.Product(series.Sum(first, wide), share, size)

	return series.Exponent(whole, size), series.Product(both, share, size)
}

func shifted(values []int) []int {
	return append([]int{0}, values[:len(values)-1]...)
}

func answers(most, modulo int) []int {
	size := 1

	for size <= most {
		size *= 2
	}

	series := shared.NewSeries(2*size, modulo)
	root := []int{0, 1}

	for len(root) < size {
		next := 2 * len(root)
		root = append(root, make([]int, len(root))...)
		power, slope := partsOf(series, root, next)
		goal := shifted(power)
		bend := series.FromOne(series.Product(goal, slope, next))
		gap := make([]int, next)

		for index, value := range root {
			gap[index] = (goal[index] - value + modulo) % modulo
		}

		root = series.Sum(root, series.Product(gap, series.Inverse(bend, next), next))
	}

	power, slope := partsOf(series, root, size)
	under := series.FromOne(series.Product(shifted(power), slope, size))

	return series.Inverse(series.Product(power, under, size), size)
}

func main() {
	most, modulo := shared.ReadPair()
	found := answers(max(2, most), modulo)
	out := bufio.NewWriter(os.Stdout)
	defer out.Flush()
	factorial := 1

	for index := 1; index <= most; index++ {
		factorial = factorial * index % modulo
		fmt.Fprintln(out, factorial*found[index]%modulo)
	}
}
