use shared::{read_int, read_ints};

fn main() {
    read_int();
    let games = read_ints();
    let kept = (0..=games.len()).map(|split| {
        let failures = games[..split].iter().filter(|game| **game == 0).count();
        let successes = games[split..].iter().filter(|game| **game == 1).count();
        failures + successes
    });

    println!("{}", kept.max().unwrap());
}
