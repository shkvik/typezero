package main

import (
	"algorithms/shared"
	"fmt"
	"strconv"
	"strings"
)

func main() {
	size := shared.ReadInt()
	numbers := []string{strconv.Itoa(size)}

	for number := 1; number < size; number++ {
		numbers = append(numbers, strconv.Itoa(number))
	}

	fmt.Println(strings.Join(numbers, " "))
}
