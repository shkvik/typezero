package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	shared.ReadInt()
	first, second := shared.ReadInts(), shared.ReadInts()
	better, worse := 0, 0

	for index := range first {
		if first[index] > second[index] {
			better++
		}
		if first[index] < second[index] {
			worse++
		}
	}
	if better > 0 {
		fmt.Println(worse/better + 1)
	} else {
		fmt.Println(-1)
	}
}
