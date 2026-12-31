package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	number := shared.ReadText()
	names := []string{"byte", "short", "int", "long"}

	for index, most := range []string{"127", "32767", "2147483647", "9223372036854775807"} {
		if len(number) < len(most) || len(number) == len(most) && number <= most {
			fmt.Println(names[index])

			return
		}
	}

	fmt.Println("BigInteger")
}
