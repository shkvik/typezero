package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func main() {
	count := shared.ReadInt()
	hamsters := shared.ReadText()
	extra := strings.Count(hamsters, "X") - count/2
	from, to := "x", "X"

	if extra > 0 {
		from, to = to, from
	}

	fmt.Println(shared.Abs(extra))
	fmt.Println(strings.Replace(hamsters, from, to, shared.Abs(extra)))
}
