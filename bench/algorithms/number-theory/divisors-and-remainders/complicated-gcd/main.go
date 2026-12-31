package main

import (
	"fmt"
)

func main() {
	var first, last string
	fmt.Scan(&first, &last)

	if first != last {
		first = "1"
	}

	fmt.Println(first)
}
