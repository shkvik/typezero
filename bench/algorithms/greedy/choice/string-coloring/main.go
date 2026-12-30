package solution

import "strings"

func colorString(text string) string {
	var colors strings.Builder
	lastFirst := 'a'
	lastSecond := 'a'

	for _, letter := range text {
		if letter >= lastFirst {
			lastFirst = letter
			colors.WriteByte('0')
		} else if letter >= lastSecond {
			lastSecond = letter
			colors.WriteByte('1')
		} else {
			return ""
		}
	}

	return colors.String()
}
