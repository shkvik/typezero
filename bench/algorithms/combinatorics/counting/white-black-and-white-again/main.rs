use shared::{read_triple, Factorials};

const MODULO: i64 = 1_000_000_009;

fn main() {
    let (days, good, bad) = read_triple();
    let factorials = Factorials::new(5000, MODULO);
    let mut ways = 0;

    for black in 1..=days - 2 {
        let white = days - black;
        let first = factorials.choose(good - 1, white - 1) * (white - 1) % MODULO;
        ways = (ways + first * factorials.choose(bad - 1, black - 1)) % MODULO;
    }

    println!("{}", ways * factorials.of(good) % MODULO * factorials.of(bad) % MODULO);
}
