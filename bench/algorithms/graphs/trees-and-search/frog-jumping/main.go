package main

import (
	"algorithms/shared"
	"fmt"
)

func gcd(one, other int) int {
	if other == 0 {
		return one
	}

	return gcd(other, one%other)
}

// sumTo adds the reached places for all the limits up to the last, when all the multiples of the step are reached.
func sumTo(last, step int) int {
	blocks, rest := (last+1)/step, (last+1)%step

	return step*blocks*(blocks+1)/2 + rest*(blocks+1)
}

func main() {
	most, a, b := shared.ReadTriple()
	step := gcd(a, b)
	width := min(most, a+b)
	seen := make([]bool, width+1)
	count, total := 1, 1
	seen[0] = true

	for limit := 1; limit <= width; limit++ {
		if limit >= a && seen[limit-a] && !seen[limit] {
			stack := []int{limit}
			seen[limit] = true

			for len(stack) > 0 {
				place := stack[len(stack)-1]
				stack = stack[:len(stack)-1]
				count++

				for _, next := range []int{place - b, place + a} {
					if next >= 0 && next <= limit && !seen[next] {
						seen[next] = true
						stack = append(stack, next)
					}
				}
			}
		}

		total += count
	}

	fmt.Println(total + sumTo(most, step) - sumTo(width, step))
}
