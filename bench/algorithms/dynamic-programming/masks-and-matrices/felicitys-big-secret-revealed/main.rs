use shared::{read_int, read_text};

const MODULO: i64 = 1_000_000_007;
const MASKS: usize = 1 << 20;

fn main() {
    let size = read_int() as usize;
    let bits: Vec<usize> = read_text().trim().bytes().map(|bit| (bit - b'0') as usize).collect();
    // The ways to come to a place with the set of numbers that are cut out; a number has up to five bits.
    let mut rows = vec![vec![0i64; MASKS]; 6];
    let mut pending = vec![0i64; MASKS];
    let mut total = 0;

    for place in 0..=size {
        total += (1..=20).map(|most| rows[place % 6][(1 << most) - 1]).sum::<i64>();
        let is_kept = place > 0 && bits[place - 1] == 0;

        for (sum, own) in pending.iter_mut().zip(&rows[place % 6]) {
            *sum = if is_kept { (*sum + own) % MODULO } else { *own };
        }

        pending[0] += 1;
        rows[place % 6].fill(0);

        if place == size || bits[place] == 0 {
            continue;
        }

        let mut value = 0;

        for length in 1..=5.min(size - place) {
            value = value * 2 + bits[place + length - 1];

            if value > 20 {
                break;
            }

            let goal = &mut rows[(place + length) % 6];

            for (mask, count) in pending.iter().enumerate().filter(|(_, count)| **count > 0) {
                let cell = &mut goal[mask | 1 << (value - 1)];
                *cell = (*cell + count) % MODULO;
            }
        }
    }

    println!("{}", total % MODULO);
}
