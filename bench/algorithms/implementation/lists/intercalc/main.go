package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	shared.ReadInt()
	numbers := shared.ReadInts()
	fmt.Println(slices.Max(numbers) ^ numbers[len(numbers)-1])
}
