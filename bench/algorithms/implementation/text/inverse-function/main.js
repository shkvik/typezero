import { readLine } from "../../../shared/shared.js";

const kSize = 32768;
const wanted = Number((readLine() ?? "").trim());

function readTokens() {
  const tokens = [];
  let word = "";

  while (true) {
    const line = readLine();

    if (line === undefined) {
      break;
    }

    for (const letter of `${line} `) {
      const isPart =
        (letter >= "a" && letter <= "z") || (letter >= "0" && letter <= "9");

      if (isPart) {
        word += letter;
        continue;
      }

      if (word !== "") {
        tokens.push(word);
        word = "";
      }

      if (letter > " ") {
        tokens.push(letter);
      }
    }
  }

  return tokens;
}

class Parser {
  constructor(tokens) {
    this.nodes = [];
    this.steps = [];
    this.tokens = tokens;
    this.place = 0;
    this.program();
  }

  peek() {
    return this.tokens[this.place] ?? "";
  }

  take() {
    const token = this.peek();

    this.place++;

    return token;
  }

  node(kind, left, right) {
    this.nodes.push({ kind, left, right });

    return this.nodes.length - 1;
  }

  program() {
    while (this.take() !== "{") {
      continue;
    }

    while (this.peek() !== "}") {
      let test = -1;

      if (this.peek() === "if") {
        this.take();
        this.take();
        test = this.condition();
        this.take();
      }

      this.take();
      this.steps.push({ test, value: this.sum() });
      this.take();
    }
  }

  condition() {
    const left = this.sum();
    const kind = this.take();

    if (kind === "=") {
      this.take();
    }

    return this.node(kind, left, this.sum());
  }

  sum() {
    let left = this.product();

    while (this.peek() === "+" || this.peek() === "-") {
      const kind = this.take();

      left = this.node(kind, left, this.product());
    }

    return left;
  }

  product() {
    let left = this.factor();

    while (this.peek() === "*" || this.peek() === "/") {
      const kind = this.take();

      left = this.node(kind, left, this.factor());
    }

    return left;
  }

  factor() {
    const token = this.take();

    if (token === "n") {
      return this.node("n", 0, 0);
    }

    if (token === "f") {
      this.take();

      const inner = this.sum();

      this.take();

      return this.node("f", inner, 0);
    }

    return this.node("number", Number(token), 0);
  }
}

const parser = new Parser(readTokens());
const values = [];

function evaluate(place, n) {
  const node = parser.nodes[place];

  if (node === undefined) {
    return 0;
  }

  if (node.kind === "n") {
    return n;
  }

  if (node.kind === "number") {
    return node.left;
  }

  const left = evaluate(node.left, n);

  if (node.kind === "f") {
    return values[left];
  }

  const right = evaluate(node.right, n);

  switch (node.kind) {
    case "+":
      return (left + right) % kSize;
    case "-":
      return (left - right + kSize) % kSize;
    case "*":
      return (left * right) % kSize;
    case "/":
      return right !== 0 ? Math.trunc(left / right) : 0;
    case "<":
      return left < right ? 1 : 0;
    case ">":
      return left > right ? 1 : 0;
    default:
      return left === right ? 1 : 0;
  }
}

for (let n = 0; n < kSize; n++) {
  for (const step of parser.steps) {
    if (step.test < 0 || evaluate(step.test, n) === 1) {
      values.push(evaluate(step.value, n));
      break;
    }
  }
}

console.log(values.lastIndexOf(wanted));
