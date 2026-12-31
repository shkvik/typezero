package main

import (
	"algorithms/shared"
	"fmt"
)

func isFree(branch, taken int) bool {
	for factor := 2; factor <= taken && factor*factor <= branch; factor++ {
		if branch%factor == 0 {
			return false
		}
	}

	return true
}

func main() {
	taken, branch := shared.ReadPair()

	for branch > taken && !isFree(branch, taken) {
		branch--
	}
	if branch == taken {
		branch = -1
	}

	fmt.Println(branch)
}
