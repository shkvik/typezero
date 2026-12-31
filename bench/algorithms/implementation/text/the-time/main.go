package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	var hours, minutes int
	fmt.Sscanf(shared.ReadText(), "%d:%d", &hours, &minutes)
	later := hours*60 + minutes + shared.ReadInt()
	fmt.Printf("%02d:%02d\n", later/60%24, later%60)
}
