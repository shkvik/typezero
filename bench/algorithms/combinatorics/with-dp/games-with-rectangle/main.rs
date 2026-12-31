use shared::{read_triple, Factorials};

const MODULO: i64 = 1_000_000_007;

fn main() {
    let (height, width, moves) = read_triple();
    let factorials = Factorials::new(1000, MODULO);
    println!(
        "{}",
        factorials.choose(height - 1, 2 * moves) * factorials.choose(width - 1, 2 * moves) % MODULO
    );
}
