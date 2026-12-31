use shared::read_pair;

/// The numbers of the form 4k + 1 are looked through; a place in a block is k.
const BLOCK: i64 = 1 << 18;

fn small_primes(limit: i64) -> Vec<i64> {
    let mut primes: Vec<i64> = Vec::new();
    let mut number = 3;

    while number * number <= limit {
        if primes.iter().take_while(|prime| *prime * *prime <= number).all(|prime| number % prime != 0) {
            primes.push(number);
        }

        number += 2;
    }

    primes
}

fn main() {
    let (low, high) = read_pair();
    let primes = small_primes(high);
    let mut nexts: Vec<i64> = primes.iter().map(|prime| (prime * prime - 1) / 4).collect();
    let from = ((low + 2) / 4).max(1);
    let to = (high - 1) / 4;
    let mut days = if low <= 2 && high >= 2 { 1 } else { 0 };

    for block in (0..=to).step_by(BLOCK as usize) {
        let mut is_composite = vec![false; BLOCK as usize];

        for (next, prime) in nexts.iter_mut().zip(&primes) {
            let mut place = *next - block;

            while place < BLOCK {
                is_composite[place as usize] = true;
                place += prime;
            }

            *next = place + block;
        }

        for place in (from - block).max(0)..=(to - block).min(BLOCK - 1) {
            if !is_composite[place as usize] {
                days += 1;
            }
        }
    }

    println!("{days}");
}
