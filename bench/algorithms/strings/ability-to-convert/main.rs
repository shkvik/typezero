use shared::{read_int, read_text};

const MOST: i64 = 1_000_000_000_000_000_000;

fn main() {
    let base = read_int();
    let text = read_text();
    let mut best: Vec<Option<i64>> = vec![Some(0)];

    for end in 1..=text.len() {
        let mut found: Option<i64> = None;

        for start in end.saturating_sub(10)..end {
            let piece = &text[start..end];
            let digit: i64 = piece.parse().unwrap();
            let Some(before) = best[start] else {
                continue;
            };

            let is_wrong = digit >= base || (piece.len() > 1 && piece.starts_with('0'));

            if is_wrong || before > (MOST - digit) / base {
                continue;
            }

            let value = before * base + digit;
            found = Some(found.map_or(value, |found| found.min(value)));
        }

        best.push(found);
    }

    println!("{}", best[text.len()].unwrap());
}
