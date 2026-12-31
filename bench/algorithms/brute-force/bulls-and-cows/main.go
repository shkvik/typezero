package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
	"strconv"
	"strings"
)

type guess struct {
	digits      string
	bulls, cows int
}

func isDifferent(secret string) bool {
	for index := range secret {
		if strings.IndexByte(secret, secret[index]) != index {
			return false
		}
	}

	return true
}

func fits(secret string, own guess) bool {
	bulls, cows := 0, 0

	for index := range secret {
		if own.digits[index] == secret[index] {
			bulls++
		} else if strings.IndexByte(own.digits, secret[index]) >= 0 {
			cows++
		}
	}

	return bulls == own.bulls && cows == own.cows
}

func main() {
	guesses := make([]guess, shared.ReadInt())

	for index := range guesses {
		words := shared.ReadWords()
		bulls, _ := strconv.Atoi(words[1])
		cows, _ := strconv.Atoi(words[2])
		guesses[index] = guess{words[0], bulls, cows}
	}

	secrets := []string{}

	for value := range 10000 {
		secret := fmt.Sprintf("%04d", value)
		isWrong := func(own guess) bool { return !fits(secret, own) }

		if isDifferent(secret) && !slices.ContainsFunc(guesses, isWrong) {
			secrets = append(secrets, secret)
		}
	}

	switch len(secrets) {
	case 0:
		fmt.Println("Incorrect data")
	case 1:
		fmt.Println(secrets[0])
	default:
		fmt.Println("Need more data")
	}
}
