package main

import (
	"algorithms/shared"
	"fmt"
	"strconv"
	"strings"
)

func main() {
	kids := shared.ReadInt()
	place := 0
	thrown := []string{}

	for step := 1; step < kids; step++ {
		place = (place + step) % kids
		thrown = append(thrown, strconv.Itoa(place+1))
	}

	fmt.Println(strings.Join(thrown, " "))
}
