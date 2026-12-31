use shared::read_int;

const MODULO: i64 = 1_000_000_007;

fn main() {
    let (mut own, mut other) = (0, 0);

    for _ in 0..read_int() {
        (own, other) = (other, (own + other + 1) % MODULO);
    }

    println!("{}", (own + other) % MODULO);
}
