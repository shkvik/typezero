package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
	"strings"
)

const (
	modulo = 1_000_000_009
	most   = 10
)

func main() {
	length, count := shared.ReadPair()
	words := make([]string, count)
	prefixes := []string{""}

	for index := range words {
		words[index] = shared.ReadText()

		for size := range words[index] {
			prefixes = append(prefixes, words[index][:size+1])
		}
	}

	slices.Sort(prefixes)
	prefixes = slices.Compact(prefixes)
	goals := make([][4]int, len(prefixes))
	covers := make([]int, len(prefixes))

	for node, prefix := range prefixes {
		for letter, symbol := range "ACGT" {
			// The longest known end of the text.
			text := prefix + string(symbol)
			place, isKnown := slices.BinarySearch(prefixes, text)

			for !isKnown {
				text = text[1:]
				place, isKnown = slices.BinarySearch(prefixes, text)
			}

			goals[node][letter] = place
		}

		for _, word := range words {
			if strings.HasSuffix(prefix, word) {
				covers[node] = max(covers[node], len(word))
			}
		}
	}

	// The ways by the known end and the number of the last letters that are not covered yet.
	ways := make([][most + 1]int, len(prefixes))
	ways[0][0] = 1

	for range length {
		next := make([][most + 1]int, len(prefixes))

		for node, row := range ways {
			for open, sum := range row {
				if sum == 0 {
					continue
				}

				for _, goal := range goals[node] {
					if covers[goal] > open {
						next[goal][0] += sum % modulo
					} else if open < most {
						next[goal][open+1] += sum % modulo
					}
				}
			}
		}

		ways = next
	}

	total := 0

	for _, row := range ways {
		total += row[0] % modulo
	}

	fmt.Println(total % modulo)
}
