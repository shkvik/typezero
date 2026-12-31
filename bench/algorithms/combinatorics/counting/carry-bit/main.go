package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func main() {
	length, carries := shared.ReadPair()
	powers := []int{1}

	for index := range length {
		powers = append(powers, powers[index]*3%modulo)
	}
	if carries == 0 {
		fmt.Println(powers[length])

		return
	}

	factorials := shared.NewFactorials(length, modulo)
	zeros := length - carries
	total := 0

	for groups := 1; groups <= carries; groups++ {
		ones := factorials.Choose(carries-1, groups-1)
		closed := factorials.Choose(zeros, groups) * shared.At(powers, length-2*groups)
		open := factorials.Choose(zeros, groups-1) * shared.At(powers, length-2*groups+1)
		total = (total + ones*((closed+open)%modulo)) % modulo
	}

	fmt.Println(total)
}
