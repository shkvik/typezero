package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	have := shared.ReadInts()
	fmt.Println(min(have[0], have[1], have[2]/2, have[3]/7, have[4]/4))
}
