package main

import (
	"algorithms/shared"
	"fmt"
	"strconv"
)

func main() {
	words := shared.ReadWords()
	number := words[0]
	wanted, _ := strconv.Atoi(words[1])
	zeroes, removed := 0, 0

	for place := len(number) - 1; place >= 0 && zeroes < wanted; place-- {
		if number[place] == '0' {
			zeroes++
		} else {
			removed++
		}
	}
	if zeroes < wanted {
		removed = len(number) - 1
	}

	fmt.Println(removed)
}
