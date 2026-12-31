use shared::read_pair;

const MODULO: i64 = 1_000_000_007;

fn ways(size: i64) -> i64 {
    let (mut now, mut next) = (1, 1);

    for _ in 0..size {
        (now, next) = (next, (now + next) % MODULO);
    }

    now
}

fn main() {
    let (rows, columns) = read_pair();
    println!("{}", 2 * (ways(rows) + ways(columns) - 1 + MODULO) % MODULO);
}
