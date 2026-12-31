package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
	"strconv"
	"strings"
)

func main() {
	balls, baskets := shared.ReadPair()
	order := make([]int, baskets)

	for index := range order {
		order[index] = index + 1
	}

	distance := func(basket int) int { return shared.Abs(baskets + 1 - 2*basket) }
	slices.SortStableFunc(order, func(one, other int) int { return distance(one) - distance(other) })
	var text strings.Builder

	for ball := range balls {
		text.WriteString(strconv.Itoa(order[ball%baskets]) + "\n")
	}

	fmt.Print(text.String())
}
