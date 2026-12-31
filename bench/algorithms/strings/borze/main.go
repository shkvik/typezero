package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func main() {
	fmt.Println(strings.NewReplacer("--", "2", "-.", "1", ".", "0").Replace(shared.ReadText()))
}
