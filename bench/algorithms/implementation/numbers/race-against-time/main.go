package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	numbers := shared.ReadInts()
	h, m, s := numbers[0], numbers[1], numbers[2]
	one, other := numbers[3]%12*3600, numbers[4]%12*3600
	between := 0

	for _, hand := range []int{h%12*3600 + m*60 + s, m*720 + s*12, s * 720} {
		if min(one, other) < hand && hand < max(one, other) {
			between++
		}
	}
	if between%3 == 0 {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
