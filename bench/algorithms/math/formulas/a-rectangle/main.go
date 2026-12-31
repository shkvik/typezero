package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	corners := shared.ReadInts()
	wide := (corners[2] - corners[0]) / 2
	high := (corners[3] - corners[1]) / 2
	fmt.Println((wide+1)*(high+1) + wide*high)
}
