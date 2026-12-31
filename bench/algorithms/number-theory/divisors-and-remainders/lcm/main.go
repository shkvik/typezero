package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	value := shared.ReadInt()
	count := 0

	for divisor := 1; divisor*divisor <= value; divisor++ {
		switch {
		case divisor*divisor == value:
			count++
		case value%divisor == 0:
			count += 2
		}
	}

	fmt.Println(count)
}
