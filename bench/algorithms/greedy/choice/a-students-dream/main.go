package main

import (
	"algorithms/shared"
	"fmt"
)

func isComfortable(girl, boy int) bool {
	return boy >= girl-1 && boy <= 2*(girl+1)
}

func main() {
	girlLeft, girlRight := shared.ReadPair()
	boyLeft, boyRight := shared.ReadPair()

	if isComfortable(girlLeft, boyRight) || isComfortable(girlRight, boyLeft) {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
