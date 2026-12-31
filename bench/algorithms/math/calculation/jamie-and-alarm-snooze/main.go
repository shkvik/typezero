package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	step := shared.ReadInt()
	hours, minutes := shared.ReadPair()
	time := hours*60 + minutes
	presses := 0

	for time/60%10 != 7 && time%60%10 != 7 {
		time = (time - step + 1440) % 1440
		presses++
	}

	fmt.Println(presses)
}
