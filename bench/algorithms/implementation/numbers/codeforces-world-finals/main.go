package main

import (
	"algorithms/shared"
	"fmt"
)

var days = []int{31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31}

func readDate() (date [3]int) {
	fmt.Sscanf(shared.ReadText(), "%d.%d.%d", &date[0], &date[1], &date[2])

	return date
}

func isAdult(day, month, year, now int) bool {
	if month > 12 {
		return false
	}

	last := days[month-1]

	if month == 2 && year%4 == 0 {
		last++
	}

	return day <= last && ((year+18)*12+month)*31+day <= now
}

func main() {
	finals, birth := readDate(), readDate()
	now := (finals[2]*12+finals[1])*31 + finals[0]
	isPossible := false

	for i := range 3 {
		for j := range 3 {
			if i != j {
				isPossible = isPossible || isAdult(birth[i], birth[j], birth[3-i-j], now)
			}
		}
	}
	if isPossible {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
