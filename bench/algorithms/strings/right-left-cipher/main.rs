use shared::read_text;
use std::collections::VecDeque;

fn main() {
    let mut letters: VecDeque<char> = read_text().chars().collect();
    let mut result = Vec::new();

    while !letters.is_empty() {
        let letter = if letters.len() % 2 == 0 { letters.pop_back() } else { letters.pop_front() };
        result.extend(letter);
    }

    println!("{}", result.iter().rev().collect::<String>());
}
