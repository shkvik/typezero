package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	students, ratio := shared.ReadPair()
	diplomas := students / 2 / (ratio + 1)
	certificates := diplomas * ratio
	fmt.Println(diplomas, certificates, students-diplomas-certificates)
}
