package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func main() {
	fmt.Println(strings.Join(strings.Fields(strings.ReplaceAll(shared.ReadText(), "WUB", " ")), " "))
}
