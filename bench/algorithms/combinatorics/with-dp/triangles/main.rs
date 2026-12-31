use shared::read_int;

const MODULO: i64 = 1_000_000_009;

fn main() {
    let levels = read_int();
    let (mut half, mut product, mut power) = (2, 1, 4);

    for _ in (4..=levels).step_by(2) {
        product = product * (power - 3 + MODULO) % MODULO;
        power = power * 2 % MODULO;
        half = (half + 4 * product) % MODULO;
    }

    println!("{}", 2 * (half * half + 1) % MODULO);
}
