package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 998_244_353

func sizeOf(count int) int {
	size := 1

	for size < count {
		size *= 2
	}

	return size
}

// rising gives the product of x + number for all the numbers of a range.
func rising(series *shared.Series, from, to int) []int {
	if from > to {
		return []int{1}
	}
	if from == to {
		return []int{from, 1}
	}

	middle := (from + to) / 2

	return series.Product(rising(series, from, middle), rising(series, middle+1, to), sizeOf(to-from+2))
}

func main() {
	bags, front, back := shared.ReadTriple()
	picks := front + back - 2

	if front == 0 || back == 0 || picks > bags-1 {
		fmt.Println(0)

		return
	}

	cycles := rising(shared.NewSeries(2*sizeOf(bags+1), modulo), 0, bags-2)[picks]
	fmt.Println(cycles * shared.NewFactorials(picks, modulo).Choose(picks, front-1) % modulo)
}
