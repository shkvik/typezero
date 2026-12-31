package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 998_244_353

func main() {
	suits, ranks := shared.ReadPair()
	paths := make([]int, ranks+2)
	paths[0] = 1

	for range ranks {
		next := make([]int, ranks+2)

		for extra := 0; extra <= ranks; extra++ {
			next[extra] = (shared.At(paths, extra-1) + paths[extra+1]) % modulo
		}

		paths = next
	}

	ways := make([]int, ranks+1)
	ways[0] = 1

	for suit := 1; suit < suits; suit++ {
		next := make([]int, ranks+1)

		for extra := range next {
			for own := 0; own <= extra; own++ {
				next[extra] = (next[extra] + ways[extra-own]*paths[own]) % modulo
			}
		}

		ways = next
	}

	total := 0

	for extra, count := range ways {
		total = (total + count*paths[extra]) % modulo
	}

	fmt.Println(total)
}
