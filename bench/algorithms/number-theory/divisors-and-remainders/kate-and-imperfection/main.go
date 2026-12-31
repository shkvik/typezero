package main

import (
	"algorithms/shared"
	"bufio"
	"fmt"
	"os"
	"slices"
)

func main() {
	size := shared.ReadInt()
	largest := slices.Repeat([]int{1}, size+1)

	for divisor := 1; divisor <= size; divisor++ {
		for multiple := 2 * divisor; multiple <= size; multiple += divisor {
			largest[multiple] = divisor
		}
	}

	slices.Sort(largest)
	out := bufio.NewWriter(os.Stdout)
	defer out.Flush()

	for _, value := range largest[2:] {
		fmt.Fprint(out, value, " ")
	}
}
