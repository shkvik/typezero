package main

import (
	"algorithms/shared"
	"cmp"
	"fmt"
	"slices"
)

func main() {
	sticks := shared.ReadInts()
	slices.Sort(sticks)
	best := max(sticks[0]+sticks[1]-sticks[2], sticks[1]+sticks[2]-sticks[3])
	fmt.Println([]string{"IMPOSSIBLE", "SEGMENT", "TRIANGLE"}[cmp.Compare(best, 0)+1])
}
