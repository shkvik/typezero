package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	exams, sum := shared.ReadPair()
	fmt.Println(max(0, 3*exams-sum))
}
