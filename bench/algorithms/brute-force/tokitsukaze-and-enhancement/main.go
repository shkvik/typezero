package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	fmt.Println([]string{"1 A", "0 A", "1 B", "2 A"}[shared.ReadInt()%4])
}
