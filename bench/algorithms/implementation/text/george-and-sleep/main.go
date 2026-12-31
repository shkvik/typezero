package main

import (
	"algorithms/shared"
	"fmt"
)

func readMinutes() int {
	var hours, minutes int
	fmt.Sscanf(shared.ReadText(), "%d:%d", &hours, &minutes)

	return hours*60 + minutes
}

func main() {
	now := readMinutes()
	time := (now - readMinutes() + 1440) % 1440
	fmt.Printf("%02d:%02d\n", time/60, time%60)
}
