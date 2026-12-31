use shared::{read_int, read_words};
use std::collections::HashSet;

struct Guess {
    digits: Vec<u8>,
    bulls: i64,
    cows: i64,
}

fn fits(secret: &[u8], guess: &Guess) -> bool {
    let mut bulls = 0;
    let mut cows = 0;

    for (own, digit) in secret.iter().zip(&guess.digits) {
        if own == digit {
            bulls += 1;
        } else if guess.digits.contains(own) {
            cows += 1;
        }
    }

    bulls == guess.bulls && cows == guess.cows
}

fn main() {
    let guesses: Vec<Guess> = (0..read_int())
        .map(|_| {
            let words = read_words();
            Guess {
                digits: words[0].bytes().collect(),
                bulls: words[1].parse().unwrap(),
                cows: words[2].parse().unwrap(),
            }
        })
        .collect();
    let secrets: Vec<String> = (0..10000)
        .map(|value| format!("{value:04}"))
        .filter(|secret| secret.bytes().collect::<HashSet<u8>>().len() == 4)
        .filter(|secret| guesses.iter().all(|guess| fits(secret.as_bytes(), guess)))
        .collect();
    match secrets.as_slice() {
        [] => println!("Incorrect data"),
        [secret] => println!("{secret}"),
        _ => println!("Need more data"),
    }
}
