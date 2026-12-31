use shared::read_int;

const MODULO: i64 = 998_244_353;

fn main() {
    let size = read_int();
    let mut share = 1;
    let mut lost = 0;

    for factor in (2..=size).rev() {
        share = share * factor % MODULO;
        lost = (lost + share) % MODULO;
    }

    println!("{}", (share * size - lost + MODULO) % MODULO);
}
