package main

import (
	"algorithms/shared"
	"fmt"
	"strconv"
)

func main() {
	words := shared.ReadWords()
	number, _ := strconv.Atoi(words[0])

	switch {
	case words[2] == "week" && (number == 5 || number == 6):
		fmt.Println(53)
	case words[2] == "week":
		fmt.Println(52)
	case number == 31:
		fmt.Println(7)
	case number == 30:
		fmt.Println(11)
	default:
		fmt.Println(12)
	}
}
