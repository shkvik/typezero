package main

import (
	"algorithms/shared"
	"fmt"
)

const far = 1_000_000_000_000_000

type key struct{ least, count int }

var known = map[key]int{}

func luckyDigit(digit int) int {
	if digit == 4 || digit == 7 {
		return 1
	}

	return 0
}

func lucky(value int) int {
	count := 0

	for rest := value; rest > 0; rest /= 10 {
		count += luckyDigit(rest % 10)
	}

	return count
}

func shortened(least, digit int) int {
	if digit >= least%10 {
		return least / 10
	}

	return least/10 + 1
}

func single(least, count int) int {
	if count < 0 {
		return far
	}
	if least <= 9 {
		value := least

		if count >= 2 {
			value = 0

			for range count {
				value = value*10 + 4
			}
		}

		for lucky(value) != count {
			value++
		}

		return value
	}
	if ready, ok := known[key{least, count}]; ok {
		return ready
	}

	best := far

	for digit := range 10 {
		head := single(shortened(least, digit), count-luckyDigit(digit))

		if head < far {
			best = min(best, head*10+digit)
		}
	}

	known[key{least, count}] = best

	return best
}

func headsOf(counts []int, digit int) []int {
	heads := []int{}

	for index, count := range counts {
		place := digit + index
		head := count - luckyDigit(place%10)

		if head < 0 || place/10 < len(heads) && heads[place/10] != head {
			return nil
		}
		if place/10 == len(heads) {
			heads = append(heads, head)
		}
	}

	return heads
}

func smallest(counts []int, least, depth int) int {
	if len(counts) == 1 {
		return single(least, counts[0])
	}
	if depth > 13 {
		return far
	}

	best := far

	for digit := range 10 {
		heads := headsOf(counts, digit)

		if heads == nil {
			continue
		}

		head := smallest(heads, shortened(least, digit), depth+1)

		if head < far {
			best = min(best, head*10+digit)
		}
	}

	return best
}

func interval(start, length int) int {
	if length >= 1000 {
		head := start / 10
		last := (start + length - 1) / 10

		return interval(head, last-head+1)*10 + start%10
	}

	counts := make([]int, length)

	for index := range counts {
		counts[index] = lucky(start + index)
	}

	return smallest(counts, start+1, 0)
}

func main() {
	fmt.Println(interval(shared.ReadPair()))
}
