package main

import (
	"algorithms/shared"
	"fmt"
)

// firstFrom gives the smallest number from "low" + 1 on that fits; all the numbers after it fit too.
func firstFrom(low int, fits func(int) bool) int {
	high := 2_000_000_000

	for high-low > 1 {
		middle := (low + high) / 2

		if fits(middle) {
			high = middle
		} else {
			low = middle
		}
	}

	return high
}

func main() {
	packs, fence := shared.ReadPair()

	if fence >= 2_000_000_000 || fence*(fence+1)/2 >= packs {
		fmt.Println(firstFrom(0, func(middle int) bool { return middle*(middle+1)/2 >= packs }))

		return
	}

	wall := fence * (fence - 1) / 2
	low := firstFrom(fence, func(middle int) bool { return middle*middle-wall > packs }) - 1
	rest := packs - (low*low - wall)
	fmt.Println(2*low - fence + (rest+low-1)/low)
}
