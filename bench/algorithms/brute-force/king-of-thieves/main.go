package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	shared.ReadInt()
	level := shared.ReadText()
	isGood := false

	for start := range level {
		for step := 1; start+4*step < len(level); step++ {
			platforms := 0

			for index := range 5 {
				if level[start+index*step] == '*' {
					platforms++
				}
			}

			isGood = isGood || platforms == 5
		}
	}
	if isGood {
		fmt.Println("yes")
	} else {
		fmt.Println("no")
	}
}
