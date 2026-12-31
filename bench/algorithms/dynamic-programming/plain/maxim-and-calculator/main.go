package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func isPrime(value int) bool {
	for divisor := 2; divisor*divisor <= value; divisor++ {
		if value%divisor == 0 {
			return false
		}
	}

	return true
}

// smooth gives the numbers up to a limit that have only small prime factors, in order.
func smooth(largest, most int) []int {
	numbers := []int{1}

	for factor := 2; factor <= largest; factor++ {
		if !isPrime(factor) {
			continue
		}

		merged := []int{}
		place, source := 0, 0

		for {
			own, next := most+1, most+1

			if place < len(numbers) {
				own = numbers[place]
			}
			if source < len(merged) {
				next = merged[source] * factor
			}
			if min(own, next) > most {
				break
			}
			if own < next {
				place++
			} else {
				source++
			}

			merged = append(merged, min(own, next))
		}

		numbers = merged
	}

	return numbers
}

func main() {
	low, high, moves := shared.ReadTriple()
	numbers := smooth(moves, high)
	steps, isGood := slices.Repeat([]int{1000}, len(numbers)), make([]bool, len(numbers))
	steps[0] = 0

	for factor := 2; factor <= moves; factor++ {
		source := 0

		for index, number := range numbers {
			for numbers[source]*factor < number {
				source++
			}
			if numbers[source]*factor == number {
				steps[index] = min(steps[index], steps[source]+1)
				isGood[index] = isGood[index] || steps[index]+factor <= moves
			}
		}
	}

	total := 0

	for index, number := range numbers {
		if number >= low && isGood[index] {
			total++
		}
	}

	fmt.Println(total)
}
