use shared::{read_int, read_ints};

const MODULO: i64 = 1_000_000_007;

fn main() {
    read_int();
    let steps = read_ints();
    read_int();
    let bad = read_ints();
    let size = 1usize << steps.len();
    let mut sums = vec![0u32; size];

    for (index, step) in steps.iter().enumerate() {
        let (known, next) = sums.split_at_mut(1 << index);

        for (sum, own) in next.iter_mut().zip(known) {
            *sum = (*own + *step as u32).min(2_000_000_000);
        }
    }

    let mut ways = vec![0u32; size];
    ways[0] = 1;

    for mask in 1..size {
        if bad.contains(&(sums[mask] as i64)) {
            continue;
        }

        let mut total = 0;
        let mut left = mask;

        while left != 0 {
            let rest = left & (left - 1);
            total += ways[mask ^ left ^ rest] as i64;
            left = rest;
        }

        ways[mask] = (total % MODULO) as u32;
    }

    println!("{}", ways[size - 1]);
}
