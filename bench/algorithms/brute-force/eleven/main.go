package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func main() {
	length := shared.ReadInt()
	members := map[int]bool{}

	for now, next := 1, 1; now <= length; now, next = next, now+next {
		members[now] = true
	}

	var name strings.Builder

	for place := 1; place <= length; place++ {
		if members[place] {
			name.WriteByte('O')
		} else {
			name.WriteByte('o')
		}
	}

	fmt.Println(name.String())
}
