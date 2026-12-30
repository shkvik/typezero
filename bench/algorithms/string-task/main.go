package solution

import "strings"

func processString(text string) string {
	var result strings.Builder

	for _, letter := range strings.ToLower(text) {
		if !strings.ContainsRune("aoyeui", letter) {
			result.WriteByte('.')
			result.WriteRune(letter)
		}
	}

	return result.String()
}
