package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	sides := shared.ReadInts()
	fmt.Println(2*(sides[0]+sides[1]+sides[3]) + 4)
}
