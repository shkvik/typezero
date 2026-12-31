package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	lights := [][]int{shared.ReadInts(), shared.ReadInts(), shared.ReadInts(), shared.ReadInts()}
	isPossible := false

	for part := range 4 {
		hasCar := false

		for lane := range 3 {
			hasCar = hasCar || lights[part][lane] == 1 || lights[(part+lane+1)%4][lane] == 1
		}

		isPossible = isPossible || lights[part][3] == 1 && hasCar
	}
	if isPossible {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
