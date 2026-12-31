package main

import (
	"algorithms/shared"
	"fmt"
	"strconv"
	"strings"
)

func main() {
	place := shared.ReadInt()
	var line strings.Builder

	for number := 1; line.Len() < place; number++ {
		line.WriteString(strconv.Itoa(number))
	}

	fmt.Println(line.String()[place-1 : place])
}
