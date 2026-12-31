package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	lines := [][]int{shared.ReadInts(), shared.ReadInts(), shared.ReadInts()}
	sum := 0

	for _, line := range lines {
		sum += line[0] + line[1] + line[2]
	}

	for index, line := range lines {
		line[index] = sum/2 - line[0] - line[1] - line[2]
		fmt.Println(line[0], line[1], line[2])
	}
}
