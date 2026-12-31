package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func smallest(a, b, c, d int) string {
	number := func(start string, fours, sevens int, end string) string {
		return start + strings.Repeat("4", fours) + strings.Repeat("47", c) + strings.Repeat("7", sevens) + end
	}

	switch {
	case c == d+1 && a >= c && b >= c:
		return number("", a-c, b-c, "")
	case c == d && a > c && b >= c:
		return number("", a-c-1, b-c, "4")
	case c == d && a == c && b > c:
		return number("7", 0, b-c-1, "")
	case d == c+1 && a >= d && b >= d:
		return number("7", a-d, b-d, "4")
	}

	return "-1"
}

func main() {
	numbers := shared.ReadInts()
	fmt.Println(smallest(numbers[0], numbers[1], numbers[2], numbers[3]))
}
