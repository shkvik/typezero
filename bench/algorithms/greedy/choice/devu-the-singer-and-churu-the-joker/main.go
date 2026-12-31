package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	songs, duration := shared.ReadPair()
	singing := shared.Sum(shared.ReadInts())

	if singing+10*(songs-1) > duration {
		fmt.Println(-1)
	} else {
		fmt.Println((duration - singing) / 5)
	}
}
