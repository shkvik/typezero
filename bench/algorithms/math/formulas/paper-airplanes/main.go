package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	numbers := shared.ReadInts()
	people, planes, sheet, pack := numbers[0], numbers[1], numbers[2], numbers[3]
	sheets := (planes + sheet - 1) / sheet * people
	fmt.Println((sheets + pack - 1) / pack)
}
