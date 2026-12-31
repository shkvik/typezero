package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	start, end := shared.ReadPair()
	time, change := shared.ReadPair()
	path := 0

	for second := range time {
		path += min(start+second*change, end+(time-1-second)*change)
	}

	fmt.Println(path)
}
