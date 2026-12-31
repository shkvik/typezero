package main

import (
	"algorithms/shared"
	"fmt"
)

func canSeat(rows int, groups []int) bool {
	fours, twos, ones := rows, 2*rows, 0
	pairs, singles := 0, 0

	for _, left := range groups {
		for left >= 3 {
			if fours > 0 {
				fours--
				left -= 4
			} else if twos > 0 {
				twos--
				left -= 2
			} else {
				return false
			}
		}
		if left == 2 {
			pairs++
		} else if left == 1 {
			singles++
		}
	}

	for range pairs {
		if twos > 0 {
			twos--
		} else if fours > 0 {
			fours--
			ones++
		} else {
			singles += 2
		}
	}

	return singles <= ones+twos+2*fours
}

func main() {
	rows, _ := shared.ReadPair()

	if canSeat(rows, shared.ReadInts()) {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
