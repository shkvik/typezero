package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	isProper := true

	for range 8 {
		line := shared.ReadText()
		isProper = isProper && (line == "WBWBWBWB" || line == "BWBWBWBW")
	}
	if isProper {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
