use shared::{power, read_int};

const MODULO: i64 = 1_000_000_007;

fn main() {
    let years = read_int();

    if years == 0 {
        println!("1");

        return;
    }

    let half = power(2, years - 1, MODULO);
    println!("{}", half * ((2 * half + 1) % MODULO) % MODULO);
}
