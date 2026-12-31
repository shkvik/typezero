package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	number := shared.ReadInt()
	sum := 0

	for row := 1; sum < number; row++ {
		sum += row
	}
	if sum == number {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
