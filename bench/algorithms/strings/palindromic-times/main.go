package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	var hour, minute int
	fmt.Sscanf(shared.ReadText(), "%d:%d", &hour, &minute)

	for {
		time := (hour*60 + minute + 1) % 1440
		hour, minute = time/60, time%60

		if hour == minute%10*10+minute/10 {
			break
		}
	}

	fmt.Printf("%02d:%02d\n", hour, minute)
}
