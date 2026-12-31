package main

import (
	"algorithms/shared"
	"bufio"
	"fmt"
	"os"
)

func main() {
	size := shared.ReadInt()

	if size%4 > 1 {
		fmt.Println(-1)

		return
	}

	lucky := make([]int, size+1)
	lucky[(size+1)/2] = (size + 1) / 2

	for place := 1; place < size/2; place += 2 {
		lucky[place] = place + 1
		lucky[place+1] = size - place + 1
		lucky[size-place+1] = size - place
		lucky[size-place] = place
	}

	out := bufio.NewWriter(os.Stdout)
	defer out.Flush()

	for _, value := range lucky[1:] {
		fmt.Fprint(out, value, " ")
	}
}
