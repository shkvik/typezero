package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	intervals := shared.ReadInts()
	slices.Sort(intervals)
	isPossible := intervals[0] == 1 || slices.Equal(intervals[:2], []int{2, 2}) ||
		slices.Equal(intervals, []int{3, 3, 3}) || slices.Equal(intervals, []int{2, 4, 4})
	if isPossible {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
