package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func main() {
	words := shared.ReadWords()
	seconds := shared.ReadInt() % 4
	from, to := strings.Index("v<^>", words[0]), strings.Index("v<^>", words[1])
	isRight := (from+seconds)%4 == to
	isLeft := (from+4-seconds)%4 == to

	switch {
	case isRight == isLeft:
		fmt.Println("undefined")
	case isRight:
		fmt.Println("cw")
	default:
		fmt.Println("ccw")
	}
}
