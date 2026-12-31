use shared::read_text;

fn cheapest(digits: &[u8]) -> [usize; 28] {
    let mut best = [3; 28];

    for number in 0..1000 {
        let chosen = [number / 100, number / 10 % 10, number % 10];
        let changes =
            chosen.iter().zip(digits).filter(|(digit, own)| **digit != (*own - b'0') as usize).count();
        let sum: usize = chosen.iter().sum();
        best[sum] = best[sum].min(changes);
    }

    best
}

fn main() {
    let digits = read_text().into_bytes();
    let right = cheapest(&digits[3..]);
    let costs = cheapest(&digits[..3]).into_iter().zip(right).map(|(one, other)| one + other);
    println!("{}", costs.min().unwrap());
}
