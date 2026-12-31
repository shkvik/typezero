use shared::{power, read_triple};

const MODULO: i64 = 1_000_000_007;

fn main() {
    let (wanted, first, second) = read_triple();
    let share = power(first + second, MODULO - 2, MODULO);
    let chance_a = first * share % MODULO;
    let chance_b = second * share % MODULO;
    let ratio = first * power(second, MODULO - 2, MODULO) % MODULO;
    let size = wanted as usize;
    let mut expected = vec![vec![0; size + 1]; size + 1];

    for letters in (1..=size).rev() {
        for pairs in (0..=size).rev() {
            expected[letters][pairs] = if letters + pairs >= size {
                ((letters + pairs) as i64 + ratio) % MODULO
            } else {
                (chance_a * expected[letters + 1][pairs] + chance_b * expected[letters][pairs + letters])
                    % MODULO
            };
        }
    }

    println!("{}", expected[1][0]);
}
