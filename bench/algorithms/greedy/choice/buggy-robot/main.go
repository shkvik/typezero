package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func main() {
	shared.ReadText()
	commands := shared.ReadText()
	sideways := min(strings.Count(commands, "L"), strings.Count(commands, "R"))
	upright := min(strings.Count(commands, "U"), strings.Count(commands, "D"))
	fmt.Println(2 * (sideways + upright))
}
