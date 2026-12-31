package main

import (
	"algorithms/shared"
	"fmt"
	"strconv"
)

func points(part string) int {
	if len(part) > 7 || len(part) > 1 && part[0] == '0' {
		return -1
	}

	value, _ := strconv.Atoi(part)

	if value > 1_000_000 {
		return -1
	}

	return value
}

func main() {
	text := shared.ReadText()
	most := -1

	for first := 1; first < len(text); first++ {
		for second := first + 1; second < len(text); second++ {
			a, b, c := points(text[:first]), points(text[first:second]), points(text[second:])

			if min(a, b, c) >= 0 {
				most = max(most, a+b+c)
			}
		}
	}

	fmt.Println(most)
}
