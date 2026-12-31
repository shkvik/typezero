package main

import (
	"algorithms/shared"
	"fmt"
)

type bar struct {
	width, height int
}

func (b bar) times(factor int) int {
	total := 0

	for _, side := range []int{b.width, b.height} {
		for ; side%factor == 0; side /= factor {
			total++
		}
	}

	return total
}

func (b bar) rest() int {
	area := b.width * b.height

	for _, factor := range []int{2, 3} {
		for area%factor == 0 {
			area /= factor
		}
	}

	return area
}

func (b *bar) reduce(factor int) {
	if b.width%factor == 0 {
		b.width = b.width / factor * (factor - 1)
	} else {
		b.height = b.height / factor * (factor - 1)
	}
}

func main() {
	var first, second bar
	first.width, first.height = shared.ReadPair()
	second.width, second.height = shared.ReadPair()

	if first.rest() != second.rest() {
		fmt.Println(-1)

		return
	}

	minutes := 0

	for _, factor := range []int{3, 2} {
		for ; first.times(factor) > second.times(factor); minutes++ {
			first.reduce(factor)
		}

		for ; second.times(factor) > first.times(factor); minutes++ {
			second.reduce(factor)
		}
	}

	fmt.Println(minutes)
	fmt.Println(first.width, first.height)
	fmt.Println(second.width, second.height)
}
