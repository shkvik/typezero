package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

const most = 4_000_000_000

var choose [20][20]int

// count gives the strings of a length where each digit can still be used so many times.
func count(left []int, length int) int {
	ways := make([]int, length+1)
	ways[0] = 1

	for _, room := range left {
		next := make([]int, length+1)

		for used, own := range ways {
			for added := 0; added <= min(room, length-used); added++ {
				sum := min(most, own*choose[length-used][added])
				next[used+added] = min(most, next[used+added]+sum)
			}
		}

		ways = next
	}

	return ways[length]
}

func main() {
	for row := range choose {
		choose[row][0] = 1

		for taken := 1; taken <= row; taken++ {
			choose[row][taken] = choose[row-1][taken-1] + choose[row-1][taken]
		}
	}

	rank, room := shared.ReadPair()
	left := slices.Repeat([]int{room}, 16)
	length := 1
	left[1]--

	for {
		own := 15 * count(left, length-1)

		if own >= rank {
			break
		}

		rank -= own
		length++
	}

	left[1]++
	answer := ""

	for place := range length {
		for digit := range 16 {
			if left[digit] == 0 || place == 0 && digit == 0 {
				continue
			}

			left[digit]--
			own := count(left, length-place-1)

			if own >= rank {
				answer += "0123456789abcdef"[digit : digit+1]
				break
			}

			rank -= own
			left[digit]++
		}
	}

	fmt.Println(answer)
}
