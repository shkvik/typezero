use shared::{power, read_triple, Factorials};

const MODULO: i64 = 998_244_353;

fn main() {
    let (bricks, colors, changes) = read_triple();
    let places = Factorials::new(bricks, MODULO).choose(bricks - 1, changes);
    println!("{}", places * colors % MODULO * power(colors - 1, changes, MODULO) % MODULO);
}
