package main

import (
	"algorithms/shared"
	"bufio"
	"fmt"
	"os"
)

const modulo = 998_244_353

func main() {
	size, first := shared.ReadPair()
	answer, ways := make([]int, size+1), make([]int, size+1)
	ways[0] = 1
	least := 0

	for step := first; least+step <= size; step++ {
		least += step
		next := make([]int, size+1)

		for place := least; place <= size; place++ {
			next[place] = (ways[place-step] + next[place-step]) % modulo
			answer[place] = (answer[place] + next[place]) % modulo
		}

		ways = next
	}

	out := bufio.NewWriter(os.Stdout)
	defer out.Flush()

	for _, value := range answer[1:] {
		fmt.Fprint(out, value, " ")
	}
}
