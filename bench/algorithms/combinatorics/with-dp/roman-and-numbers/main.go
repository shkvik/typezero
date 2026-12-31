package main

import (
	"algorithms/shared"
	"fmt"
	"strconv"
)

func main() {
	words := shared.ReadWords()
	modulo, _ := strconv.Atoi(words[1])
	var counts, steps [10]int

	for _, digit := range words[0] {
		counts[digit-'0']++
	}

	// A state is how many of each digit are used, as one number.
	states := 1

	for digit, count := range counts {
		steps[digit] = states
		states *= count + 1
	}

	ways := make([]int, states*modulo)
	ways[0] = 1

	for state := range states {
		own := ways[state*modulo : (state+1)*modulo]

		for digit, step := range steps {
			if state/step%(counts[digit]+1) == counts[digit] || state == 0 && digit == 0 {
				continue
			}

			next := ways[(state+step)*modulo:]

			for rest, count := range own {
				next[(rest*10+digit)%modulo] += count
			}
		}
	}

	fmt.Println(ways[(states-1)*modulo])
}
