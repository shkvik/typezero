package main

import (
	"algorithms/shared"
	"fmt"
	"strconv"
	"strings"
	"unicode"
)

const size = 32768

type node struct {
	kind        string
	number      int
	left, right *node
}

func (own *node) value(n int, values []int) int {
	switch own.kind {
	case "n":
		return n
	case "number":
		return own.number
	case "f":
		return values[own.left.value(n, values)]
	}

	left, right := own.left.value(n, values), own.right.value(n, values)

	switch own.kind {
	case "+":
		return (left + right) % size
	case "-":
		return (left - right + size) % size
	case "*":
		return left * right % size
	case "/":
		return left / right
	}
	if own.kind == "<" && left < right || own.kind == ">" && left > right || own.kind == "=" && left == right {
		return 1
	}

	return 0
}

type step struct{ test, value *node }

type parser struct {
	tokens []string
	place  int
}

func tokensOf(text string) []string {
	tokens := []string{}
	isWord := false

	for _, letter := range text {
		isPart := unicode.IsLetter(letter) || unicode.IsDigit(letter)

		if isPart && isWord {
			tokens[len(tokens)-1] += string(letter)
		} else if !unicode.IsSpace(letter) {
			tokens = append(tokens, string(letter))
		}

		isWord = isPart
	}

	return tokens
}

func (p *parser) peek() string {
	return p.tokens[p.place]
}

func (p *parser) take() string {
	p.place++

	return p.tokens[p.place-1]
}

func (p *parser) program() (steps []step) {
	for p.take() != "{" {
	}

	for p.peek() != "}" {
		var test *node

		if p.peek() == "if" {
			p.place += 2
			test = p.condition()
			p.place++
		}

		p.place++
		steps = append(steps, step{test, p.sum()})
		p.place++
	}

	return steps
}

func (p *parser) condition() *node {
	left := p.sum()
	kind := p.take()

	if kind == "=" {
		p.place++
	}

	return &node{kind: kind, left: left, right: p.sum()}
}

func (p *parser) sum() *node {
	left := p.product()

	for p.peek() == "+" || p.peek() == "-" {
		left = &node{kind: p.take(), left: left, right: p.product()}
	}

	return left
}

func (p *parser) product() *node {
	left := p.factor()

	for p.peek() == "*" || p.peek() == "/" {
		left = &node{kind: p.take(), left: left, right: p.factor()}
	}

	return left
}

func (p *parser) factor() *node {
	token := p.take()

	switch token {
	case "n":
		return &node{kind: "n"}
	case "f":
		p.place++
		inner := p.sum()
		p.place++

		return &node{kind: "f", left: inner}
	}

	number, _ := strconv.Atoi(token)

	return &node{kind: "number", number: number}
}

func main() {
	wanted := shared.ReadInt()
	var text strings.Builder

	for !strings.Contains(text.String(), "}") {
		text.WriteString(shared.ReadText() + " ")
	}

	steps := (&parser{tokens: tokensOf(text.String())}).program()
	values := []int{}
	answer := -1

	for n := range size {
		for _, own := range steps {
			if own.test == nil || own.test.value(n, values) == 1 {
				values = append(values, own.value.value(n, values))
				break
			}
		}
		if values[n] == wanted {
			answer = n
		}
	}

	fmt.Println(answer)
}
