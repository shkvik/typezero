package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func deadOf(garland string, color byte) int {
	dead := 0

	for bulb := strings.IndexByte(garland, color) % 4; bulb < len(garland); bulb += 4 {
		if garland[bulb] == '!' {
			dead++
		}
	}

	return dead
}

func main() {
	garland := shared.ReadText()
	fmt.Println(deadOf(garland, 'R'), deadOf(garland, 'B'), deadOf(garland, 'Y'), deadOf(garland, 'G'))
}
