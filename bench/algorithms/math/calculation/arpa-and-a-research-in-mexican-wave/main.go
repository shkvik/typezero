package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	count, wave, time := shared.ReadTriple()
	fmt.Println(min(time, wave, count+wave-time))
}
