use shared::{power, read_pair};

const MODULO: i64 = 1_000_000_007;

fn main() {
    let (length, most) = read_pair();
    let size = most as usize;
    let mut powers = vec![0; size + 1];
    let mut mobius = vec![0; size + 1];
    let mut is_composite = vec![false; size + 1];
    let mut primes: Vec<usize> = Vec::new();
    powers[1] = 1;
    mobius[1] = 1;

    for value in 2..=size {
        if !is_composite[value] {
            primes.push(value);
            mobius[value] = -1;
            powers[value] = power(value as i64, length, MODULO);
        }

        for prime in &primes {
            let next = value * prime;

            if next > size {
                break;
            }

            is_composite[next] = true;
            powers[next] = powers[value] * powers[*prime] % MODULO;

            if value % prime == 0 {
                break;
            }

            mobius[next] = -mobius[value];
        }
    }

    let mut changes = vec![0; size + 1];

    for divisor in 1..=size {
        let sign = mobius[divisor];

        if sign == 0 {
            continue;
        }

        for times in 1..=size / divisor {
            changes[times * divisor] += sign * (powers[times] - powers[times - 1]);
        }
    }

    let mut count = 0;
    let mut total = 0;

    for bound in 1..=size {
        count = (count + changes[bound]).rem_euclid(MODULO);
        total = (total + (count ^ bound as i64)) % MODULO;
    }

    println!("{total}");
}
