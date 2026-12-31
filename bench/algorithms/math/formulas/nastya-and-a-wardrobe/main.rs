use shared::{power, read_pair};

const MODULO: i64 = 1_000_000_007;

fn main() {
    let (dresses, months) = read_pair();

    if dresses == 0 {
        println!("0");

        return;
    }

    let start = (2 * (dresses % MODULO) - 1 + MODULO) % MODULO;
    println!("{}", (start * power(2, months, MODULO) + 1) % MODULO);
}
