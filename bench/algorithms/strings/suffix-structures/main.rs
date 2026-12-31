use shared::read_text;

fn counts(word: &str) -> [usize; 26] {
    let mut letters = [0; 26];

    for letter in word.bytes() {
        letters[(letter - b'a') as usize] += 1;
    }

    letters
}

fn is_part(word: &str, part: &str) -> bool {
    let mut letters = word.chars();
    part.chars().all(|wanted| letters.any(|letter| letter == wanted))
}

fn main() {
    let from = read_text();
    let to = read_text();
    let is_enough = counts(&from).iter().zip(counts(&to)).all(|(have, needed)| *have >= needed);
    let answer = if !is_enough {
        "need tree"
    } else if from.len() == to.len() {
        "array"
    } else if is_part(&from, &to) {
        "automaton"
    } else {
        "both"
    };

    println!("{answer}");
}
