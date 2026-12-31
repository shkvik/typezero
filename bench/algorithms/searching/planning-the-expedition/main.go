package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	people, _ := shared.ReadPair()
	var counts [101]int

	for _, kind := range shared.ReadInts() {
		counts[kind]++
	}

	days := 0

	for length := 1; length <= 100; length++ {
		fed := 0

		for _, count := range counts {
			fed += count / length
		}
		if fed >= people {
			days = length
		}
	}

	fmt.Println(days)
}
