package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	hand := shared.ReadInt()
	counts := map[rune]int{}
	canPress := true

	for range 4 {
		for _, panel := range shared.ReadText() {
			counts[panel]++
			canPress = canPress && (panel == '.' || counts[panel] <= 2*hand)
		}
	}
	if canPress {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
