use shared::{power, read_pair, Factorials};

const MODULO: i64 = 998_244_353;

fn main() {
    let (count, most) = read_pair();
    let factorials = Factorials::new(count.max(most) + 1, MODULO);
    let chains = |length: i64| power(length + 1, most - length + 1, MODULO) * factorials.of(length) % MODULO;
    let mut total = 1;

    for length in 1..=count.min(most) {
        let before = if length == 1 { 1 } else { chains(length - 1) };
        let own = (chains(length) - before + MODULO) % MODULO;
        total = (total + own * factorials.arrange(count, length)) % MODULO;
    }

    println!("{total}");
}
