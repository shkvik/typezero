package main

import (
	"algorithms/shared"
	"fmt"
	"strconv"
	"strings"
)

func pairs(count int) int {
	return count * (count - 1) / 2
}

func triples(count int) int {
	return count * (count - 1) * (count - 2) / 6
}

func main() {
	words := shared.ReadWords()
	maps, _ := strconv.Atoi(words[0])
	whole, part, _ := strings.Cut(words[1], ".")
	wanted, _ := strconv.Atoi(whole + (part + "0000")[:4])
	studied := 0

	for {
		other := maps - studied
		good := 2*triples(studied) + 2*pairs(studied)*other + studied*pairs(other)

		if good*10_000 >= 2*triples(maps)*wanted {
			break
		}

		studied++
	}

	fmt.Println(studied)
}
