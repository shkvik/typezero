package main

import (
	"algorithms/shared"
	"fmt"
)

func gcd(first, second int) int {
	if second == 0 {
		return first
	}

	return gcd(second, first%second)
}

func roundFrom(crushes []int, start int) int {
	person := start

	for calls := 1; calls <= len(crushes); calls++ {
		person = crushes[person] - 1

		if person != start {
			continue
		}
		if calls%2 == 0 {
			return calls / 2
		}

		return calls
	}

	return -1
}

func smallestTime(crushes []int) int {
	time := 1

	for person := range crushes {
		round := roundFrom(crushes, person)

		if round < 0 {
			return -1
		}

		time = time / gcd(time, round) * round
	}

	return time
}

func main() {
	shared.ReadInt()
	fmt.Println(smallestTime(shared.ReadInts()))
}
