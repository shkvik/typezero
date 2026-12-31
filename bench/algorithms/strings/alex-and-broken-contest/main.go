package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func main() {
	name := shared.ReadText()
	found := 0

	for _, friend := range []string{"Danil", "Olya", "Slava", "Ann", "Nikita"} {
		found += strings.Count(name, friend)
	}
	if found == 1 {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
