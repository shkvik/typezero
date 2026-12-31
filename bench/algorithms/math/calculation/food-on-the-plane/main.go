package main

import (
	"algorithms/shared"
	"fmt"
	"strconv"
	"strings"
)

func main() {
	place := shared.ReadText()
	last := len(place) - 1
	row, _ := strconv.Atoi(place[:last])
	row--
	seat := strings.Index("fedabc", place[last:]) + 1
	fmt.Println(row/4*16 + row%2*7 + seat)
}
