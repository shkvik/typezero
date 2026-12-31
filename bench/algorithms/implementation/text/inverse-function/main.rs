use shared::{read_int, read_text};

const SIZE: i64 = 32768;

enum Node {
    N,
    Number(i64),
    Call(Box<Node>),
    Pair(char, Box<Node>, Box<Node>),
}

impl Node {
    fn value(&self, n: i64, values: &[i64]) -> i64 {
        match self {
            Node::N => n,
            Node::Number(number) => *number,
            Node::Call(inner) => values[inner.value(n, values) as usize],
            Node::Pair(kind, left, right) => {
                let (left, right) = (left.value(n, values), right.value(n, values));

                match kind {
                    '+' => (left + right) % SIZE,
                    '-' => (left - right + SIZE) % SIZE,
                    '*' => left * right % SIZE,
                    '/' => left / right,
                    '<' => (left < right) as i64,
                    '>' => (left > right) as i64,
                    _ => (left == right) as i64,
                }
            }
        }
    }
}

struct Parser {
    tokens: Vec<String>,
    place: usize,
}

impl Parser {
    fn new(text: &str) -> Parser {
        let mut tokens: Vec<String> = Vec::new();
        let mut is_word = false;

        for letter in text.chars() {
            let is_part = letter.is_ascii_alphanumeric();

            if is_part && is_word {
                tokens.last_mut().unwrap().push(letter);
            } else if !letter.is_whitespace() {
                tokens.push(letter.to_string());
            }

            is_word = is_part;
        }

        Parser { tokens, place: 0 }
    }

    fn peek(&self) -> &str {
        &self.tokens[self.place]
    }

    fn take(&mut self) -> String {
        self.place += 1;
        self.tokens[self.place - 1].clone()
    }

    fn program(&mut self) -> Vec<(Option<Node>, Node)> {
        let mut steps = Vec::new();
        while self.take() != "{" {}

        while self.peek() != "}" {
            let mut test = None;

            if self.peek() == "if" {
                self.place += 2;
                test = Some(self.condition());
                self.place += 1;
            }

            self.place += 1;
            steps.push((test, self.sum()));
            self.place += 1;
        }

        steps
    }

    fn condition(&mut self) -> Node {
        let left = self.sum();
        let kind = self.take();

        if kind == "=" {
            self.place += 1;
        }

        Node::Pair(kind.chars().next().unwrap(), Box::new(left), Box::new(self.sum()))
    }

    fn sum(&mut self) -> Node {
        let mut left = self.product();

        while matches!(self.peek(), "+" | "-") {
            let kind = self.take().chars().next().unwrap();
            left = Node::Pair(kind, Box::new(left), Box::new(self.product()));
        }

        left
    }

    fn product(&mut self) -> Node {
        let mut left = self.factor();

        while matches!(self.peek(), "*" | "/") {
            let kind = self.take().chars().next().unwrap();
            left = Node::Pair(kind, Box::new(left), Box::new(self.factor()));
        }

        left
    }

    fn factor(&mut self) -> Node {
        let token = self.take();

        if token == "n" {
            return Node::N;
        }
        if token == "f" {
            self.place += 1;
            let inner = self.sum();
            self.place += 1;

            return Node::Call(Box::new(inner));
        }

        Node::Number(token.parse().unwrap())
    }
}

fn main() {
    let wanted = read_int();
    let mut text = String::new();

    loop {
        let line = read_text();
        text += &line;
        text.push(' ');

        if line.contains('}') {
            break;
        }
    }

    let steps = Parser::new(&text).program();
    let mut values = Vec::new();

    for n in 0..SIZE {
        let step =
            steps.iter().find(|(test, _)| test.as_ref().map_or(true, |test| test.value(n, &values) == 1));
        values.push(step.unwrap().1.value(n, &values));
    }

    println!("{}", values.iter().rposition(|value| *value == wanted).map_or(-1, |place| place as i64));
}
