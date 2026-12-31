package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func main() {
	time := shared.ReadText()
	digits := len(time)

	if time == "0" {
		fmt.Println(0)
	} else if strings.LastIndex(time, "1") == 0 {
		fmt.Println(digits / 2)
	} else {
		fmt.Println((digits + 1) / 2)
	}
}
