package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	digits := shared.ReadText()
	ways := slices.Repeat([]int{1}, 10)
	isOwn := true

	for index := 1; index < len(digits); index++ {
		next := make([]int, 10)
		digit := int(digits[index] - '0')

		for last, count := range ways {
			sum := digit + last
			next[sum/2] += count

			if sum%2 == 1 {
				next[sum/2+1] += count
			}
		}

		ways = next
		isOwn = isOwn && shared.Abs(digit-int(digits[index-1]-'0')) <= 1
	}

	answer := shared.Sum(ways)

	if isOwn {
		answer--
	}

	fmt.Println(answer)
}
