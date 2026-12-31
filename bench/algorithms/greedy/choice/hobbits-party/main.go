package main

import (
	"algorithms/shared"
	"fmt"
	"strconv"
	"strings"
)

func main() {
	hobbits := shared.ReadInt()
	days := 1

	for days*(days+1)/2 <= hobbits {
		days++
	}

	guests := make([][]string, days)
	hobbit := 1

	for first := range days {
		for second := first + 1; second < days; second++ {
			name := strconv.Itoa(hobbit)
			guests[first] = append(guests[first], name)
			guests[second] = append(guests[second], name)
			hobbit++
		}
	}

	fmt.Println(days)

	for _, list := range guests {
		fmt.Println(strings.Join(list, " "))
	}
}
