package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 998_244_353

func main() {
	size := shared.ReadInt()
	taken := []int{1}

	for index := range size {
		taken = append(taken, taken[index]*(size-index)%modulo)
	}

	all := taken[size]
	length := all * size % modulo
	answer := length * (length + 1) % modulo * ((modulo + 1) / 2) % modulo
	counts := []int{}

	for common := range size - 1 {
		count := (taken[common+1] - taken[common] + 2*shared.At(taken, common-1) + modulo) % modulo
		counts = append(counts, count)
		answer -= common * count % modulo
	}

	answer -= (size - 1) * all % modulo

	for index, count := range counts {
		own := all - count + modulo

		if index == 0 {
			own--
		}

		answer -= (size + index) * (own % modulo) % modulo
	}

	fmt.Println((answer%modulo + modulo) % modulo)
}
