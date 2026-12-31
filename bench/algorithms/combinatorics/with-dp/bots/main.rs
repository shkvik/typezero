use shared::{read_int, Factorials};

const MODULO: i64 = 1_000_000_007;

fn main() {
    let moves = read_int();
    let states = Factorials::new(2 * moves + 2, MODULO).choose(2 * moves + 2, moves + 1);
    println!("{}", (states + MODULO - 1) % MODULO);
}
