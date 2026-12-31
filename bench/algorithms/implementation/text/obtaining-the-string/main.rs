use shared::{read_int, read_text};

fn swaps(from: &str, to: &str) -> Option<Vec<String>> {
    let mut letters: Vec<char> = from.chars().collect();
    let mut moves = Vec::new();

    for (place, wanted) in to.chars().enumerate() {
        let found = place + letters[place..].iter().position(|letter| *letter == wanted)?;
        moves.extend((place + 1..=found).rev().map(|step| step.to_string()));
        letters[place..=found].rotate_right(1);
    }

    Some(moves)
}

fn main() {
    read_int();

    match swaps(&read_text(), &read_text()) {
        Some(moves) => println!("{}\n{}", moves.len(), moves.join(" ")),
        None => println!("-1"),
    }
}
