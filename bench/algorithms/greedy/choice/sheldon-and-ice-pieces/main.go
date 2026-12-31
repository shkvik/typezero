package main

import (
	"algorithms/shared"
	"fmt"
	"math"
	"strings"
)

func readDigits() (counts [10]int) {
	for _, symbol := range strings.NewReplacer("9", "6", "5", "2").Replace(shared.ReadText()) {
		counts[symbol-'0']++
	}

	return counts
}

func main() {
	wanted, pieces := readDigits(), readDigits()
	instances := math.MaxInt

	for digit, count := range wanted {
		if count > 0 {
			instances = min(instances, pieces[digit]/count)
		}
	}

	fmt.Println(instances)
}
