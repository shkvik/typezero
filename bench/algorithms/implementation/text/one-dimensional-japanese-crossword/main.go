package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func main() {
	shared.ReadInt()
	groups := strings.FieldsFunc(shared.ReadText(), func(cell rune) bool { return cell == 'W' })
	fmt.Println(len(groups))

	for _, group := range groups {
		fmt.Print(len(group), " ")
	}
}
