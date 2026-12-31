package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	_, skill := shared.ReadPair()
	problems := shared.ReadInts()
	first, last := 0, len(problems)-1

	for first <= last && problems[first] <= skill {
		first++
	}

	for last > first && problems[last] <= skill {
		last--
	}

	fmt.Println(len(problems) - (last - first + 1))
}
