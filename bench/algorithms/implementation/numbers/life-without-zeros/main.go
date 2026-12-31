package main

import (
	"algorithms/shared"
	"fmt"
	"strconv"
	"strings"
)

func withoutZeros(value int) int {
	result, _ := strconv.Atoi(strings.ReplaceAll(strconv.Itoa(value), "0", ""))

	return result
}

func main() {
	first := shared.ReadInt()
	second := shared.ReadInt()

	if withoutZeros(first)+withoutZeros(second) == withoutZeros(first+second) {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
