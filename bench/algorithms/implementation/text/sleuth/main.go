package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func main() {
	question := strings.TrimRight(shared.ReadText(), " ?")

	if strings.ContainsAny(question[len(question)-1:], "AEIOUYaeiouy") {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
