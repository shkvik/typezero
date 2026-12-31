package main

import (
	"algorithms/shared"
	"bufio"
	"fmt"
	"os"
)

const modulo = 998_244_353

func main() {
	digits := shared.ReadInt()
	powers := []int{1}

	for index := range digits {
		powers = append(powers, powers[index]*10%modulo)
	}

	out := bufio.NewWriter(os.Stdout)
	defer out.Flush()

	for free := digits - 1; free >= 1; free-- {
		fmt.Fprint(out, (180*powers[free-1]+(free-1)*810*shared.At(powers, free-2))%modulo, " ")
	}

	fmt.Fprintln(out, 10)
}
