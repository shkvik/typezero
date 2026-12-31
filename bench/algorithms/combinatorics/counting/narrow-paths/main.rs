use shared::{read_pair, Factorials};

const MODULO: i64 = 1_000_000_007;

fn main() {
    let (columns, blocked) = read_pair();
    let factorials = Factorials::new(2 * columns, MODULO);
    let mut counts = vec![0];

    for paths in 1..=columns {
        let free = columns - 1 - paths;
        let inner = if free >= 1 { free * factorials.choose(free - 1, blocked - 2) } else { 0 };
        let outer = 2 * factorials.choose(free, blocked - 1);
        counts.push((inner + outer) % MODULO);
    }

    let some: i64 = counts.iter().sum();
    counts[0] = (factorials.choose(2 * columns - 2, blocked) - some).rem_euclid(MODULO);
    let texts: Vec<String> = counts.iter().map(|count| count.to_string()).collect();
    println!("{}", texts.join(" "));
}
