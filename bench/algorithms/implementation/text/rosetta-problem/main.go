package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func main() {
	fmt.Println(strings.Count(fmt.Sprintf("%o", shared.ReadInt()), "1"))
}
