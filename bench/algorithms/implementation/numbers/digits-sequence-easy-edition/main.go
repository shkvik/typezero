package main

import (
	"algorithms/shared"
	"fmt"
	"strconv"
	"strings"
)

func main() {
	place := shared.ReadInt()
	var digits strings.Builder

	for number := 1; number <= 3000; number++ {
		digits.WriteString(strconv.Itoa(number))
	}

	fmt.Println(digits.String()[place-1 : place])
}
