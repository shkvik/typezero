package main

import (
	"algorithms/shared"
	"fmt"
	"math"
)

func root(value int) int {
	if value <= 0 {
		return 0
	}

	result := int(math.Sqrt(float64(value)))

	for result*result > value {
		result--
	}

	for (result+1)*(result+1) <= value {
		result++
	}

	return result
}

func factorsOf(size int) []int {
	smallest := make([]int, size+1)

	for factor := 2; factor <= size; factor++ {
		if smallest[factor] != 0 {
			continue
		}

		for multiple := factor; multiple <= size; multiple += factor {
			if smallest[multiple] == 0 {
				smallest[multiple] = factor
			}
		}
	}

	return smallest
}

func divisors(value int, smallest []int) []int {
	signed := []int{1}

	for rest := value; rest > 1; {
		factor := smallest[rest]

		for _, divisor := range signed {
			signed = append(signed, -divisor*factor)
		}

		for rest%factor == 0 {
			rest /= factor
		}
	}

	return signed
}

func main() {
	height, width := shared.ReadPair()
	shortest, longest, modulo := shared.ReadTriple()
	smallest := factorsOf(height)
	total := 0

	if shortest <= 1 {
		total = ((height+1)*width + (width+1)*height) % modulo
	}

	for step := 1; step <= min(height, longest); step++ {
		most := min(width, root(longest*longest-step*step))
		from := 1

		if shortest > step {
			from = root(shortest*shortest-step*step-1) + 1
		}

		sum := 0

		for _, signed := range divisors(step, smallest) {
			divisor := shared.Abs(signed)
			low := (from + divisor - 1) / divisor
			high := most / divisor

			if low > high {
				continue
			}

			count := high - low + 1
			part := count*(width+1) - divisor*(low+high)*count/2

			if signed > 0 {
				sum += part
			} else {
				sum -= part
			}
		}

		total = (total + 2*(sum%modulo*(height+1-step))) % modulo
	}

	fmt.Println(total % modulo)
}
