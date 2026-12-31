use shared::read_int;
use std::collections::{BTreeMap, BTreeSet, HashMap};

const LIMIT: usize = 1_000_000;

fn divisors_of(goal: i64) -> Vec<i64> {
    let mut divisors = BTreeSet::new();
    let mut divisor = 1;

    while divisor * divisor <= goal {
        if goal % divisor == 0 {
            divisors.insert(divisor);
            divisors.insert(goal / divisor);
        }

        divisor += 1;
    }

    divisors.into_iter().collect()
}

fn small_primes() -> Vec<i64> {
    let mut is_composite = vec![false; LIMIT + 1];
    let mut primes = Vec::new();

    for number in 2..=LIMIT {
        if !is_composite[number] {
            primes.push(number as i64);

            for other in (number * number..=LIMIT).step_by(number) {
                is_composite[other] = true;
            }
        }
    }

    primes
}

/// The prime whose power the value is.
fn base_of(value: i64, primes: &[i64]) -> Option<i64> {
    let Some(prime) =
        primes.iter().take_while(|prime| *prime * *prime <= value).find(|prime| value % *prime == 0)
    else {
        return Some(value);
    };

    let mut rest = value;

    while rest % prime == 0 {
        rest /= prime;
    }
    if rest == 1 {
        Some(*prime)
    } else {
        None
    }
}

fn main() {
    let goal = read_int();
    let divisors = divisors_of(goal);
    let primes = small_primes();
    let mut groups: BTreeMap<i64, Vec<i64>> = BTreeMap::new();

    for divisor in divisors.iter().filter(|divisor| **divisor > 2) {
        if let Some(base) = base_of(divisor - 1, &primes) {
            groups.entry(base).or_default().push(*divisor);
        }
    }

    let places: HashMap<i64, usize> =
        divisors.iter().enumerate().map(|(index, divisor)| (*divisor, index)).collect();
    let mut ways = vec![0; divisors.len()];
    ways[0] = 1i64;

    for list in groups.values() {
        for index in (0..divisors.len()).rev() {
            let fits = list.iter().filter(|own| divisors[index] % **own == 0);
            let sum: i64 = fits.map(|own| ways[places[&(divisors[index] / own)]]).sum();
            ways[index] += sum;
        }
    }

    println!("{}", ways[ways.len() - 1]);
}
