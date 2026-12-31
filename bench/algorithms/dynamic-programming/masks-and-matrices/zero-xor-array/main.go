package main

import (
	"algorithms/shared"
	"fmt"
	"math/bits"
)

const modulo = 998_244_353

// countBelow gives the ways to take a number below each bound so that they have the given xor.
func countBelow(bounds []int, xor int) int {
	above := xor

	for _, bound := range bounds {
		above ^= bound
	}

	total := 0

	for bit := 60; bit >= 0 && above>>(bit+1) == 0; bit-- {
		whole := 1 << bit
		// The parity of this bit, while all the numbers still go along their bounds, and after one of them is free.
		tight, free := [2]int{1, 0}, [2]int{0, 0}

		for _, bound := range bounds {
			rest := bound & (whole - 1) % modulo

			if bound>>bit&1 == 1 {
				loose := whole % modulo
				free = [2]int{
					(free[1]*rest + free[0]*loose + tight[0]) % modulo,
					(free[0]*rest + free[1]*loose + tight[1]) % modulo,
				}

				tight = [2]int{tight[1] * rest % modulo, tight[0] * rest % modulo}
			} else {
				free = [2]int{free[0] * rest % modulo, free[1] * rest % modulo}
				tight = [2]int{tight[0] * rest % modulo, tight[1] * rest % modulo}
			}
		}

		total += free[xor>>bit&1]
	}

	return total % modulo
}

func main() {
	shared.ReadInt()
	values := shared.ReadInts()
	xor, gaps := 0, len(values)-1

	for _, value := range values {
		xor ^= value
	}

	total := 0

	for mask := range 1 << gaps {
		bounds := make([]int, gaps)

		for gap := range bounds {
			if mask>>gap&1 == 1 {
				bounds[gap] = values[gap]
			} else {
				bounds[gap] = values[gap+1] + 1
			}
		}

		count := countBelow(bounds, xor)

		if bits.OnesCount(uint(mask))%2 == 1 {
			count = modulo - count
		}

		total += count
	}

	fmt.Println(total % modulo)
}
