use shared::{power, read_pair, Factorials};

const MODULO: i64 = 998_244_353;

fn main() {
    let (steps, share) = read_pair();
    let tenth = power(10_000, MODULO - 2, MODULO);
    let up = share * tenth % MODULO;
    let down = (10_000 - share) * tenth % MODULO;
    let factorials = Factorials::new(steps, MODULO);
    let size = steps as usize;
    // The chances of a good row and of a pair of them after so many steps, by the balance before.
    let mut good = vec![vec![0; size + 2]; size + 1];
    let mut pairs = vec![vec![0; size + 2]; size + 1];

    for count in 0..=size {
        let chosen: Vec<i64> = (0..=count).map(|part| factorials.choose(count as i64, part as i64)).collect();

        for balance in 0..=size - count {
            let mut own = (count == 0) as i64;

            for part in 0..count {
                let higher = up * good[part][balance + 1];
                let lower = if balance > 0 { down * good[part][balance - 1] } else { 0 };
                let ways = factorials.choose(count as i64 - 1, part as i64);
                let rest = ways * pairs[count - 1 - part][balance] % MODULO;
                own = (own + (higher + lower) % MODULO * rest) % MODULO;
            }

            good[count][balance] = own;
            let mut both = 0;

            for part in 0..=count {
                let first = chosen[part] * good[part][balance] % MODULO;
                both = (both + first * good[count - part][balance]) % MODULO;
            }

            pairs[count][balance] = both;
        }
    }

    let all = (1..=steps).fold(1, |all, count| all * (2 * count - 1) % MODULO);
    println!("{}", good[size][0] * power(all, MODULO - 2, MODULO) % MODULO);
}
