use shared::{read_triple, Factorials};

const MODULO: i64 = 998_244_353;

fn bridges(factorials: &Factorials, one: i64, other: i64) -> i64 {
    (0..=one.min(other)).fold(0, |ways, count| {
        (ways + factorials.choose(one, count) * factorials.arrange(other, count)) % MODULO
    })
}

fn main() {
    let (a, b, c) = read_triple();
    let factorials = Factorials::new(5000, MODULO);
    let first = bridges(&factorials, a, b) * bridges(&factorials, b, c) % MODULO;
    println!("{}", first * bridges(&factorials, a, c) % MODULO);
}
