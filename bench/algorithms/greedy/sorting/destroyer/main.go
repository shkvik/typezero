package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	for range shared.ReadInt() {
		shared.ReadInt()
		var counts [101]int

		for _, report := range shared.ReadInts() {
			counts[report]++
		}

		isPossible := true

		for report := 1; report <= 100; report++ {
			isPossible = isPossible && counts[report] <= counts[report-1]
		}
		if isPossible {
			fmt.Println("YES")
		} else {
			fmt.Println("NO")
		}
	}
}
