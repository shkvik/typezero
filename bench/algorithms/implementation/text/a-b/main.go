package main

import (
	"algorithms/shared"
	"fmt"
	"strconv"
	"strings"
)

func main() {
	for range shared.ReadInt() {
		sum := 0

		for _, part := range strings.Split(shared.ReadText(), "+") {
			number, _ := strconv.Atoi(part)
			sum += number
		}

		fmt.Println(sum)
	}
}
