package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	size := shared.ReadInt()
	numbers := shared.ReadInts()

	if size%2 == 1 && numbers[0]%2 == 1 && numbers[size-1]%2 == 1 {
		fmt.Println("Yes")
	} else {
		fmt.Println("No")
	}
}
