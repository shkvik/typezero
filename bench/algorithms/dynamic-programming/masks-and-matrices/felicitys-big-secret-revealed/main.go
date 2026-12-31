package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007
const masks = 1 << 20

func main() {
	size := shared.ReadInt()
	digits := shared.ReadText()
	// The ways to come to a place with the set of numbers that are cut out; a number has up to five bits.
	var rows [6][]int

	for row := range rows {
		rows[row] = make([]int, masks)
	}

	pending := make([]int, masks)
	total := 0

	for place := 0; place <= size; place++ {
		arrived := rows[place%6]

		for most := 1; most <= 20; most++ {
			total += arrived[1<<most-1]
		}

		isKept := place > 0 && digits[place-1] == '0'

		for mask, own := range arrived {
			if isKept {
				own = (own + pending[mask]) % modulo
			}

			pending[mask] = own
		}

		pending[0]++
		clear(arrived)

		if place == size || digits[place] == '0' {
			continue
		}

		value := 0

		for length := 1; length <= min(5, size-place); length++ {
			value = value*2 + int(digits[place+length-1]-'0')

			if value > 20 {
				break
			}

			goal := rows[(place+length)%6]

			for mask, count := range pending {
				if count > 0 {
					cell := mask | 1<<(value-1)
					goal[cell] = (goal[cell] + count) % modulo
				}
			}
		}
	}

	fmt.Println(total % modulo)
}
