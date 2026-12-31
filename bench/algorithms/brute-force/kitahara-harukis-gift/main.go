package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	shared.ReadInt()
	small, large := 0, 0

	for _, apple := range shared.ReadInts() {
		if apple == 100 {
			small++
		} else {
			large++
		}
	}
	if small%2 == 0 && (large%2 == 0 || small > 0) {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
