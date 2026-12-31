package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	problems, road := shared.ReadPair()
	solved := 0

	for solved < problems && 5*(solved+1)*(solved+2)/2 <= 240-road {
		solved++
	}

	fmt.Println(solved)
}
