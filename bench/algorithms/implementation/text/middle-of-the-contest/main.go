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
	middle := (readMinutes() + readMinutes()) / 2
	fmt.Printf("%02d:%02d\n", middle/60, middle%60)
}
