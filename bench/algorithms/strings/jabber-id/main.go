package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func isWord(text string) bool {
	rest := strings.Trim(strings.ToLower(text), "abcdefghijklmnopqrstuvwxyz0123456789_")

	return len(text) >= 1 && len(text) <= 16 && rest == ""
}

func isCorrect(text string) bool {
	user, rest, hasHost := strings.Cut(text, "@")
	host, resource, hasResource := strings.Cut(rest, "/")

	if !hasHost || !isWord(user) || hasResource && !isWord(resource) || len(host) > 32 {
		return false
	}

	for _, word := range strings.Split(host, ".") {
		if !isWord(word) {
			return false
		}
	}

	return true
}

func main() {
	if isCorrect(shared.ReadText()) {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
