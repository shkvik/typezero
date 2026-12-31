package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	score := shared.ReadInt()
	isPossible := false

	for houses := 0; houses <= score; houses += 1234567 {
		for cars := houses; cars <= score; cars += 123456 {
			if (score-cars)%1234 == 0 {
				isPossible = true
			}
		}
	}
	if isPossible {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
