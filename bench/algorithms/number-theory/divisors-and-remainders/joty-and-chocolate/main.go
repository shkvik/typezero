package main

import (
	"fmt"
)

func divisor(a, b int) int {
	if b == 0 {
		return a
	}

	return divisor(b, a%b)
}

func main() {
	var count, red, blue, redPrice, bluePrice int
	fmt.Scan(&count, &red, &blue, &redPrice, &bluePrice)
	both := red / divisor(red, blue) * blue
	lost := count / both * min(redPrice, bluePrice)
	fmt.Println(count/red*redPrice + count/blue*bluePrice - lost)
}
