use shared::{power, read_triple};

const MODULO: i64 = 998_244_353;

fn main() {
    let (size, base, limit) = read_triple();
    let whole = power(base, size, MODULO);
    let mut answers = vec!["1".to_string()];
    let mut ways = 1;
    let mut share = 1;

    for _ in 0..limit {
        let free = (whole - share + MODULO) % MODULO;
        let next = share * base % MODULO;
        let bases = share * (next - 1 + MODULO) % MODULO;

        if free == 0 || ways == 0 {
            ways = 0;
        } else {
            ways = ways * (free * free % MODULO) % MODULO * power(bases, MODULO - 2, MODULO) % MODULO;
        }

        answers.push(ways.to_string());
        share = next;
    }

    println!("{}", answers.join(" "));
}
