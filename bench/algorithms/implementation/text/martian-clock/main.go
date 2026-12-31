package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
	"strings"
)

func toDigits(part string) []int {
	digits := make([]int, len(part))

	for index, digit := range part {
		digits[index] = strings.IndexRune("0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ", digit)
	}

	return digits
}

func valueIn(digits []int, radix int) int {
	value := 0

	for _, digit := range digits {
		value = value*radix + digit
	}

	return value
}

func main() {
	first, second, _ := strings.Cut(shared.ReadText(), ":")
	hours, minutes := toDigits(first), toDigits(second)
	isTime := func(radix int) bool { return valueIn(hours, radix) < 24 && valueIn(minutes, radix) < 60 }

	if isTime(100) {
		fmt.Println(-1)

		return
	}

	smallest := max(1, slices.Max(hours), slices.Max(minutes)) + 1

	if !isTime(smallest) {
		fmt.Println(0)
	}

	for radix := smallest; isTime(radix); radix++ {
		fmt.Print(radix, " ")
	}
}
