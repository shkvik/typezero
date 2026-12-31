package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	angle := (shared.ReadInt()%360 + 360) % 360

	if angle == 315 {
		angle = 0
	}

	fmt.Println((angle + 44) / 90 % 4)
}
