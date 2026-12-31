package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	first, second := shared.ReadPair()
	fmt.Println([]string{"1/1", "5/6", "2/3", "1/2", "1/3", "1/6"}[max(first, second)-1])
}
