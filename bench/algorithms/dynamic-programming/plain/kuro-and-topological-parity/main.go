package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func main() {
	_, parity := shared.ReadPair()
	// Bit 0 of a state is the parity of the paths, the others say if there is an odd vertex of each color.
	var states [8]int
	states[0] = 1
	arrows, half := 1, 0

	for _, painted := range shared.ReadInts() {
		var next [8]int

		for state, ways := range states {
			for color := range 2 {
				if painted >= 0 && painted != color {
					continue
				}

				odd := state ^ 1 | 2<<color

				if state&(4>>color) == 0 {
					next[odd] = (next[odd] + ways*arrows) % modulo
					continue
				}

				next[odd] = (next[odd] + ways*half) % modulo
				next[state] = (next[state] + ways*half) % modulo
			}
		}

		states = next
		half, arrows = arrows, arrows*2%modulo
	}

	fmt.Println((states[parity] + states[parity+2] + states[parity+4] + states[parity+6]) % modulo)
}
