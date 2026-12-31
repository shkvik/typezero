package main

import (
	"algorithms/shared"
	"fmt"
	"strconv"
)

func main() {
	time := shared.ReadText()
	hours, _ := strconv.Atoi(time[:2])
	minutes, _ := strconv.Atoi(time[3:])

	for slept := 0; ; slept++ {
		now := (hours*60 + minutes + slept) % 1440

		if now/60 == now%10*10+now%60/10 {
			fmt.Println(slept)

			return
		}
	}
}
