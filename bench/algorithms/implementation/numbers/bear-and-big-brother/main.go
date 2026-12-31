package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	limak, bob := shared.ReadPair()
	years := 0

	for limak <= bob {
		limak *= 3
		bob *= 2
		years++
	}

	fmt.Println(years)
}
