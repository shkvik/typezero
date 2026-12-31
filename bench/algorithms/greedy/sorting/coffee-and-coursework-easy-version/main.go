package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	cups, pages := shared.ReadPair()
	dosages := shared.ReadInts()
	slices.Sort(dosages)
	slices.Reverse(dosages)

	for days := 1; days <= cups; days++ {
		written := 0

		for index, dosage := range dosages {
			written += max(0, dosage-index/days)
		}
		if written >= pages {
			fmt.Println(days)

			return
		}
	}

	fmt.Println(-1)
}
