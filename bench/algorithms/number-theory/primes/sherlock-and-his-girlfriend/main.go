package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
	"strings"
)

func main() {
	count := shared.ReadInt()
	colors := slices.Repeat([]string{"1"}, count+2)

	for price := 2; price <= count+1; price++ {
		if colors[price] == "1" {
			for other := price * price; other <= count+1; other += price {
				colors[other] = "2"
			}
		}
	}
	if count <= 2 {
		fmt.Println(1)
	} else {
		fmt.Println(2)
	}

	fmt.Println(strings.Join(colors[2:], " "))
}
