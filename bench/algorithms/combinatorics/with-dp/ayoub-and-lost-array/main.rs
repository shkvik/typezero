use shared::read_triple;

const MODULO: i64 = 1_000_000_007;

fn main() {
    let (size, low, high) = read_triple();
    let up_to = |limit: i64, rest: i64| (limit + 3 - rest) / 3;
    let counts = [0, 1, 2].map(|rest| up_to(high, rest) - up_to(low - 1, rest));
    let mut ways = [1, 0, 0];

    for _ in 0..size {
        ways = [0, 1, 2].map(|sum| {
            (0..3).fold(0, |total, rest| (total + counts[rest] * ways[(sum + 3 - rest) % 3]) % MODULO)
        });
    }

    println!("{}", ways[0]);
}
