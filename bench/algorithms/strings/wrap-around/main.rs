use shared::{read_int, read_text};

fn next_state(text: &str, state: usize, digit: char) -> usize {
    let seen = format!("{}{}", &text[..state], digit);
    (0..=seen.len().min(text.len())).rev().find(|size| seen.ends_with(&text[..*size])).unwrap()
}

fn main() {
    let length = read_int();
    let text = read_text();
    let size = text.len();
    let steps: Vec<[usize; 2]> =
        (0..size).map(|state| [next_state(&text, state, '0'), next_state(&text, state, '1')]).collect();
    let count_without = |start: usize| -> i64 {
        let mut ways = vec![0; size + 1];
        ways[start] = 1;

        for _ in 0..length {
            let mut next = vec![0; size + 1];

            for (state, targets) in steps.iter().enumerate() {
                for target in targets {
                    next[*target] += ways[state];
                }
            }

            ways = next;
        }

        ways[start]
    };

    let without: i64 = (0..size).map(count_without).sum();
    println!("{}", (1i64 << length) - without);
}
