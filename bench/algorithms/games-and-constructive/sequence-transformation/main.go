package main

import (
	"algorithms/shared"
	"bufio"
	"fmt"
	"os"
	"slices"
)

func main() {
	left, step := shared.ReadInt(), 1
	result := []int{}

	for left > 3 {
		odd := (left + 1) / 2
		result = append(result, slices.Repeat([]int{step}, odd)...)
		left -= odd
		step *= 2
	}
	if left == 3 {
		result = append(result, step, step, 3*step)
	} else {
		for index := 1; index <= left; index++ {
			result = append(result, index*step)
		}
	}

	out := bufio.NewWriter(os.Stdout)
	defer out.Flush()

	for _, value := range result {
		fmt.Fprint(out, value, " ")
	}
}
