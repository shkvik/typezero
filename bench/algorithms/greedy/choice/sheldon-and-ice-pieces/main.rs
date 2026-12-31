use shared::read_text;

fn read_digits() -> [usize; 10] {
    let mut counts = [0; 10];

    for symbol in read_text().bytes() {
        let digit = match symbol {
            b'9' => 6,
            b'5' => 2,
            _ => (symbol - b'0') as usize,
        };

        counts[digit] += 1;
    }

    counts
}

fn main() {
    let wanted = read_digits();
    let pieces = read_digits();
    let instances =
        wanted.iter().zip(pieces).filter(|(count, _)| **count > 0).map(|(count, have)| have / count);
    println!("{}", instances.min().unwrap());
}
