use shared::{read_pair, Factorials};

const MODULO: i64 = 1_000_003;

fn main() {
    let (bricks, width) = read_pair();
    let walls = Factorials::new(bricks + width, MODULO).choose(bricks + width, width);
    println!("{}", (walls + MODULO - 1) % MODULO);
}
