use shared::read_pair;

const MODULO: i64 = 1_000_000_007;

fn sum_to(count: i64) -> i64 {
    let mut left = count;
    let mut counts = [0, 0];
    let mut stage = 0;

    while left > 0 {
        let own = left.min(1 << stage);
        counts[stage % 2] += own;
        left -= own;
        stage += 1;
    }

    let first = counts[0] % MODULO;
    let second = counts[1] % MODULO;
    (first * first + second * (second + 1)) % MODULO
}

fn main() {
    let (from, to) = read_pair();
    println!("{}", (sum_to(to) - sum_to(from - 1) + MODULO) % MODULO);
}
