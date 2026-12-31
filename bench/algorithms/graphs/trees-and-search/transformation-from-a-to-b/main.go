package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
	"strings"
)

func main() {
	start, number := shared.ReadPair()
	steps := []int{number}

	for number > start && (number%2 == 0 || number%10 == 1) {
		if number%2 == 0 {
			number /= 2
		} else {
			number /= 10
		}

		steps = append(steps, number)
	}
	if number != start {
		fmt.Println("NO")

		return
	}

	slices.Reverse(steps)
	fmt.Println("YES")
	fmt.Println(len(steps))
	fmt.Println(strings.Trim(fmt.Sprint(steps), "[]"))
}
