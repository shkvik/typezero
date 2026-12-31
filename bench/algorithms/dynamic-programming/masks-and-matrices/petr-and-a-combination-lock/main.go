package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	angles := map[int]bool{0: true}

	for range shared.ReadInt() {
		own := shared.ReadInt()
		next := map[int]bool{}

		for angle := range angles {
			next[(angle+own)%360] = true
			next[(angle-own+360)%360] = true
		}

		angles = next
	}
	if angles[0] {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
