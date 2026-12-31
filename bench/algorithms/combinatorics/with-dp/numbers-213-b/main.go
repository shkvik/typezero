package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func main() {
	most := shared.ReadInt()
	needed := shared.ReadInts()
	factorials := shared.NewFactorials(most, modulo)
	ways := make([]int, most+1)
	ways[0] = 1

	for digit := 9; digit >= 0; digit-- {
		next := make([]int, most+1)

		for length := range next {
			places := length
			// A nought can not be the first digit.
			if digit == 0 {
				places--
			}

			for count := needed[digit]; count <= length; count++ {
				next[length] = (next[length] + ways[length-count]*factorials.Choose(places, count)) % modulo
			}
		}

		ways = next
	}

	fmt.Println(shared.Sum(ways[1:]) % modulo)
}
