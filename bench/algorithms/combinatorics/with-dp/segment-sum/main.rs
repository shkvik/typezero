use shared::read_triple;

const MODULO: i64 = 998_244_353;
const MASKS: usize = 1024;

/// The set of digits after one more; the noughts in front do not count.
fn extended(mask: usize, digit: i64) -> usize {
    if mask == 0 && digit == 0 {
        0
    } else {
        mask | 1 << digit
    }
}

fn total(top: i64, limit: u32) -> i64 {
    let mut counts = vec![0; MASKS];
    let mut sums = vec![0; MASKS];
    let mut border = 0;
    let mut value = 0;

    for symbol in top.to_string().bytes() {
        let own = (symbol - b'0') as i64;
        let mut next_counts = vec![0; MASKS];
        let mut next_sums = vec![0; MASKS];

        for mask in 0..MASKS {
            for digit in 0..10 {
                let next = extended(mask, digit);
                next_counts[next] = (next_counts[next] + counts[mask]) % MODULO;
                next_sums[next] = (next_sums[next] + sums[mask] * 10 + digit * counts[mask]) % MODULO;
            }
        }

        for digit in 0..own {
            let next = extended(border, digit);
            next_counts[next] += 1;
            next_sums[next] = (next_sums[next] + value * 10 + digit) % MODULO;
        }

        border = extended(border, own);
        value = (value * 10 + own) % MODULO;
        counts = next_counts;
        sums = next_sums;
    }

    let fits = |mask: usize| mask.count_ones() <= limit;
    let inside: i64 = (0..MASKS).filter(|mask| fits(*mask)).map(|mask| sums[mask]).sum();
    (inside + if fits(border) { value } else { 0 }) % MODULO
}

fn main() {
    let (low, high, limit) = read_triple();
    println!("{}", (total(high, limit as u32) - total(low - 1, limit as u32) + MODULO) % MODULO);
}
