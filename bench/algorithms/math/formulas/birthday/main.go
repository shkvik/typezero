package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	numbers := shared.ReadInts()
	all, friends := numbers[0], numbers[1]
	needed := numbers[2] + numbers[3]
	each := (needed + friends - 1) / friends

	if each > all/friends {
		each = -1
	}

	fmt.Println(each)
}
