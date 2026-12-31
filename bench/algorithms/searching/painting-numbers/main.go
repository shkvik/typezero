package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
	"strconv"
	"strings"
)

func main() {
	size := shared.ReadInt()
	gains := make([]int, size)

	for divisor := 1; divisor <= size; divisor++ {
		gains[divisor-1] -= size / divisor

		for number := divisor; number <= size; number += divisor {
			gains[number-1]++
		}
	}

	slices.Sort(gains)
	slices.Reverse(gains)
	sum := 0
	costs := make([]string, size)

	for index, gain := range gains {
		sum += gain
		costs[index] = strconv.Itoa(sum)
	}

	fmt.Println(strings.Join(costs, " "))
}
