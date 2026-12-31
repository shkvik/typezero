package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	count := shared.ReadInt()
	people := shared.ReadInt()
	most, sum := 0, people

	for range count {
		bench := shared.ReadInt()
		most = max(most, bench)
		sum += bench
	}

	fmt.Println(max(most, (sum+count-1)/count), most+people)
}
