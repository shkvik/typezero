package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	numbers := shared.ReadInts()
	platforms, jump, step, length := numbers[0], numbers[1], numbers[2], numbers[3]
	place := 0

	for index := 0; index < platforms && place >= index*step; index++ {
		place = max(place, ((index*step+length)/jump+1)*jump)
	}

	fmt.Println(place)
}
