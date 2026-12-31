package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	princess := float64(shared.ReadInt())
	dragon := float64(shared.ReadInt())
	delay := float64(shared.ReadInt())
	fixing := float64(shared.ReadInt())
	castle := float64(shared.ReadInt())
	bijous := 0
	place := princess * delay

	for dragon > princess {
		place += princess * place / (dragon - princess)

		if place > castle-1e-9 {
			break
		}

		bijous++
		place += princess * (place/dragon + fixing)
	}

	fmt.Println(bijous)
}
