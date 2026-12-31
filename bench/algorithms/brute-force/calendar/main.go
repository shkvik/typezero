package main

import (
	"algorithms/shared"
	"fmt"
	"time"
)

func readDay() int {
	day, _ := time.Parse("2006:01:02", shared.ReadText())

	return int(day.Unix() / 86400)
}

func main() {
	fmt.Println(shared.Abs(readDay() - readDay()))
}
