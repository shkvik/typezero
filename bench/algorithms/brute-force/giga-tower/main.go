package main

import (
	"algorithms/shared"
	"fmt"
	"strconv"
	"strings"
)

func main() {
	floor := shared.ReadInt()
	climbed := 1

	for !strings.Contains(strconv.Itoa(floor+climbed), "8") {
		climbed++
	}

	fmt.Println(climbed)
}
