use shared::read_int;

const MODULO: i64 = 1_000_000_007;

fn main() {
    let (mut home, mut away) = (1, 0);

    for _ in 0..read_int() {
        (home, away) = (3 * away % MODULO, (home + 2 * away) % MODULO);
    }

    println!("{home}");
}
