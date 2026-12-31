package main

import (
	"algorithms/shared"
	"fmt"
	"strconv"
	"strings"
)

func main() {
	from, to, base := shared.ReadTriple()
	powers := []string{}

	for power := 1; ; power *= base {
		if power >= from {
			powers = append(powers, strconv.Itoa(power))
		}
		if power > to/base {
			break
		}
	}
	if len(powers) == 0 {
		fmt.Println(-1)
	} else {
		fmt.Println(strings.Join(powers, " "))
	}
}
