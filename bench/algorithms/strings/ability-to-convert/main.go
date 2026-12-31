package main

import (
	"algorithms/shared"
	"fmt"
	"strconv"
)

const most = 1_000_000_000_000_000_000

func main() {
	base := shared.ReadInt()
	text := shared.ReadText()
	best := make([]int, len(text)+1)

	for end := 1; end <= len(text); end++ {
		best[end] = -1

		for start := max(0, end-10); start < end; start++ {
			piece := text[start:end]
			digit, _ := strconv.Atoi(piece)

			if best[start] < 0 || digit >= base || len(piece) > 1 && piece[0] == '0' {
				continue
			}
			if best[start] > (most-digit)/base {
				continue
			}

			value := best[start]*base + digit

			if best[end] < 0 || value < best[end] {
				best[end] = value
			}
		}
	}

	fmt.Println(best[len(text)])
}
