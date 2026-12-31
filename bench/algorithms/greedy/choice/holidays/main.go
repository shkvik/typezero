package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	days := shared.ReadInt()
	weeks, rest := days/7, days%7
	fmt.Println(2*weeks+max(0, rest-5), 2*weeks+min(2, rest))
}
