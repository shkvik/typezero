package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	numbers := shared.ReadInts()
	distance, reach, drive, walk, repair := numbers[0], numbers[1], numbers[2], numbers[3], numbers[4]

	if distance <= reach {
		fmt.Println(distance * drive)
	} else if repair+reach*drive >= reach*walk {
		fmt.Println(reach*drive + (distance-reach)*walk)
	} else {
		parts, rest := distance/reach, distance%reach
		whole := parts*reach*drive + (parts-1)*repair
		fmt.Println(whole + min(repair+rest*drive, rest*walk))
	}
}
