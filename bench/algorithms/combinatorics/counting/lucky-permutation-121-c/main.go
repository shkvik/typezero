package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
	"strconv"
	"strings"
)

func isLucky(value int) bool {
	return strings.Trim(strconv.Itoa(value), "47") == ""
}

// countLucky gives the lucky numbers up to a limit that begin with a value.
func countLucky(value, limit int) int {
	if value > limit {
		return 0
	}

	count := countLucky(value*10+4, limit) + countLucky(value*10+7, limit)

	if value > 0 {
		count++
	}

	return count
}

func main() {
	size, order := shared.ReadPair()
	start := size - min(size, 13)
	left := []int{}
	ways := 1

	for number := start + 1; number <= size; number++ {
		left = append(left, number)
		ways *= len(left)
	}
	if order > ways {
		fmt.Println(-1)

		return
	}

	result := countLucky(0, start)
	rest := order - 1

	for place := start + 1; place <= size; place++ {
		ways /= len(left)
		index := rest / ways
		rest %= ways

		if isLucky(place) && isLucky(left[index]) {
			result++
		}

		left = slices.Delete(left, index, index+1)
	}

	fmt.Println(result)
}
