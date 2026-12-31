package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func main() {
	sections := shared.ReadInt()
	odd := sections % 2
	fmt.Println(strings.Repeat("7", odd) + strings.Repeat("1", sections/2-odd))
}
