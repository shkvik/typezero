package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	shared.ReadInt()
	files := shared.ReadInts()
	total := 0

	for _, file := range files {
		total += file
	}

	seen := [101]bool{true}
	copied := 0

	for _, file := range files {
		for own := 1; own <= file; own++ {
			copied++

			if percent := 100 * own / file; percent == 100*copied/total {
				seen[percent] = true
			}
		}
	}

	for percent, isSeen := range seen {
		if isSeen {
			fmt.Println(percent)
		}
	}
}
