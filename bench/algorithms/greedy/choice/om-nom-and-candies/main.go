package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	numbers := shared.ReadInts()
	most, redJoy, blueJoy, red, blue := numbers[0], numbers[1], numbers[2], numbers[3], numbers[4]
	best := 0

	for count := range 100_001 {
		if count*red <= most {
			best = max(best, count*redJoy+(most-count*red)/blue*blueJoy)
		}
		if count*blue <= most {
			best = max(best, count*blueJoy+(most-count*blue)/red*redJoy)
		}
	}

	fmt.Println(best)
}
