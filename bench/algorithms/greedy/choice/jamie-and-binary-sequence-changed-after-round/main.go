package main

import (
	"algorithms/shared"
	"fmt"
	"strconv"
	"strings"
)

func main() {
	sum, extra := shared.ReadPair()
	counts := map[int]int{}
	top := 0

	for bit := range 62 {
		if sum>>bit&1 == 1 {
			counts[bit] = 1
			extra--
			top = bit
		}
	}
	if extra < 0 {
		fmt.Println("No")

		return
	}

	for counts[top] <= extra {
		extra -= counts[top]
		counts[top-1] += 2 * counts[top]
		counts[top] = 0
		top--
	}

	powers := []int{}

	for bit := top; bit >= min(top, 0)-1; bit-- {
		for range counts[bit] {
			powers = append(powers, bit)
		}
	}

	last := powers[len(powers)-1]
	powers = powers[:len(powers)-1]

	for range extra {
		last--
		powers = append(powers, last)
	}

	powers = append(powers, last)
	words := make([]string, len(powers))

	for index, power := range powers {
		words[index] = strconv.Itoa(power)
	}

	fmt.Println("Yes")
	fmt.Println(strings.Join(words, " "))
}
