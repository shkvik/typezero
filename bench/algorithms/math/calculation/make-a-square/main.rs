use shared::read_text;

fn main() {
    let digits = read_text().into_bytes();
    let mut best: Option<usize> = None;

    for mask in 1..1 << digits.len() {
        let taken: Vec<i64> = (0..digits.len())
            .filter(|index| mask >> index & 1 == 1)
            .map(|index| (digits[index] - b'0') as i64)
            .collect();
        if taken[0] == 0 {
            continue;
        }

        let value = taken.iter().fold(0, |number, digit| number * 10 + digit);
        let root = (value as f64).sqrt().round() as i64;

        if root * root == value {
            let removed = digits.len() - taken.len();
            best = Some(best.map_or(removed, |best| best.min(removed)));
        }
    }

    match best {
        Some(best) => println!("{best}"),
        None => println!("-1"),
    }
}
