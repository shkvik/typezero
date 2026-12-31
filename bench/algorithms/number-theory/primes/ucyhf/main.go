package main

import (
	"algorithms/shared"
	"fmt"
)

const size = 1_000_000

func reversed(value int) int {
	result := 0

	for left := value; left > 0; left /= 10 {
		result = result*10 + left%10
	}

	return result
}

func main() {
	isComposite := make([]bool, size)
	isComposite[1] = true

	for prime := 2; prime*prime < size; prime++ {
		if isComposite[prime] {
			continue
		}

		for place := prime * prime; place < size; place += prime {
			isComposite[place] = true
		}
	}

	left := shared.ReadInt()
	value := 1

	for left > 0 {
		value++
		other := reversed(value)

		if !isComposite[value] && other != value && !isComposite[other] {
			left--
		}
	}

	fmt.Println(value)
}
