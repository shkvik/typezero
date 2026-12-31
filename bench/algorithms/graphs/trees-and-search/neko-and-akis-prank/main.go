package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func main() {
	pairs := shared.ReadInt()
	// The nodes of one level of the trie by the number of the open brackets.
	ways := make([]int, pairs+2)
	answer := 0
	ways[0] = 1

	for length := 1; length <= 2*pairs; length++ {
		next := make([]int, pairs+2)

		for balance := range min(pairs, 2*pairs-length) + 1 {
			next[balance] = ways[balance+1]

			if balance > 0 {
				next[balance] = (next[balance] + ways[balance-1]) % modulo
			}
			if length%2 == 1 {
				answer = (answer + next[balance]) % modulo
			}
		}

		ways = next
	}

	fmt.Println(answer)
}
