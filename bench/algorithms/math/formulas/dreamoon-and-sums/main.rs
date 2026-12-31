use shared::read_pair;

fn main() {
    const MODULO: i64 = 1_000_000_007;
    let (limit, divisor) = read_pair();
    let rests = divisor * (divisor - 1) / 2 % MODULO;
    let factors = limit * (limit + 1) / 2 % MODULO;
    println!("{}", rests * ((factors * divisor + limit) % MODULO) % MODULO);
}
