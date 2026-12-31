package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	_, _, money := shared.ReadTriple()
	buy, sell := slices.Min(shared.ReadInts()), slices.Max(shared.ReadInts())
	fmt.Println(max(money, money%buy+money/buy*sell))
}
