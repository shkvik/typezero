package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func main() {
	count := shared.ReadInt()
	text := shared.ReadText()
	starts := []int{}

	for place := range text {
		if strings.IndexByte(text, text[place]) == place {
			starts = append(starts, place)
		}
	}
	if len(starts) < count {
		fmt.Println("NO")

		return
	}

	fmt.Println("YES")
	starts = append(starts[:count], len(text))

	for index := range count {
		fmt.Println(text[starts[index]:starts[index+1]])
	}
}
