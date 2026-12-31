package main

import (
	"algorithms/shared"
	"fmt"
	"strconv"
	"strings"
)

func main() {
	text := shared.ReadText()
	value, _ := strconv.Atoi(text)
	good := 0
	count := func(divisor int) {
		if strings.ContainsAny(strconv.Itoa(divisor), text) {
			good++
		}
	}

	for divisor := 1; divisor*divisor <= value; divisor++ {
		if value%divisor != 0 {
			continue
		}

		count(divisor)

		if divisor != value/divisor {
			count(value / divisor)
		}
	}

	fmt.Println(good)
}
