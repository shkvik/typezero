package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
	"strings"
)

const most = 100_000

// frame is a number that is being unfolded: how many steps are left and which divisor goes next.
type frame struct {
	value, left, next int
}

func main() {
	number, steps := shared.ReadPair()
	divisors := []int{}

	for divisor := 1; divisor*divisor <= number; divisor++ {
		if number%divisor == 0 {
			divisors = append(divisors, divisor)

			if divisor*divisor != number {
				divisors = append(divisors, number/divisor)
			}
		}
	}

	slices.Sort(divisors)
	found := []int{}

	if number > 1 && steps >= most {
		found = slices.Repeat([]int{1}, most)
	}

	known := map[int][]int{}
	stack := []frame{{number, steps, 0}}

	for len(stack) > 0 && len(found) < most {
		top := &stack[len(stack)-1]

		if top.left == 0 || top.value == 1 {
			found = append(found, top.value)
			stack = stack[:len(stack)-1]
			continue
		}

		own, isKnown := known[top.value]

		if !isKnown {
			for _, divisor := range divisors {
				if top.value%divisor == 0 {
					own = append(own, divisor)
				}
			}

			known[top.value] = own
		}
		if top.next == len(own) {
			stack = stack[:len(stack)-1]
			continue
		}

		top.next++
		stack = append(stack, frame{own[top.next-1], top.left - 1, 0})
	}

	fmt.Println(strings.Trim(fmt.Sprint(found), "[]"))
}
