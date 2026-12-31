use shared::read_pair;
use std::collections::HashSet;

fn main() {
    let (limit, wanted) = read_pair();
    let mut primes: Vec<i64> = Vec::new();

    for value in 2..=limit {
        if primes.iter().all(|prime| value % prime != 0) {
            primes.push(value);
        }
    }

    let known: HashSet<i64> = primes.iter().copied().collect();
    let found = primes.windows(2).filter(|pair| known.contains(&(pair[0] + pair[1] + 1))).count() as i64;
    println!("{}", if found >= wanted { "YES" } else { "NO" });
}
