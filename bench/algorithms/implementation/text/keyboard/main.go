package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func main() {
	const keys = "qwertyuiopasdfghjkl;zxcvbnm,./"
	step := 1

	if shared.ReadText() == "R" {
		step = -1
	}

	typed := []byte(shared.ReadText())

	for index, key := range typed {
		typed[index] = keys[strings.IndexByte(keys, key)+step]
	}

	fmt.Println(string(typed))
}
