package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	shared.ReadText()
	canvas := "?" + shared.ReadText() + "?"
	isWrong, isFree := false, false

	for index := 1; index+1 < len(canvas); index++ {
		before, color, after := canvas[index-1], canvas[index], canvas[index+1]

		if color != '?' {
			isWrong = isWrong || color == before
		} else {
			isFree = isFree || before == after || before == '?' || after == '?'
		}
	}
	if !isWrong && isFree {
		fmt.Println("Yes")
	} else {
		fmt.Println("No")
	}
}
