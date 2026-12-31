use shared::{power, read_pair};

const MODULO: i64 = 1_000_000_007;

fn main() {
    let (length, letters) = read_pair();
    let size = 2 * length as usize;
    let mut signs = vec![0; size + 1];
    let mut divisors: Vec<Vec<i64>> = vec![Vec::new(); size + 1];
    signs[1] = 1;

    for divisor in 1..=size {
        let sign = signs[divisor];

        if sign == 0 {
            continue;
        }

        for number in (divisor..=size).step_by(divisor) {
            divisors[number].push(divisor as i64);

            if number > divisor {
                signs[number] -= sign;
            }
        }
    }

    let mut powers = vec![1];

    for index in 0..length as usize {
        powers.push(powers[index] * letters % MODULO);
    }

    let coprime = |sum: i64, from: i64, to: i64| -> i64 {
        let part = |divisor: &i64| signs[*divisor as usize] * (to / divisor - (from - 1) / divisor);
        divisors[sum as usize].iter().map(part).sum()
    };

    let mut total = 0;

    for common in 1..length {
        let most = (length - 1) / common;

        for sum in 2..=2 * most {
            let pairs = coprime(sum, (sum - most).max(1), most.min(sum - 1));
            let free = common.max(sum * common - length);
            total = (total + pairs * powers[free as usize]) % MODULO;
        }
    }

    println!("{}", total * power(powers[length as usize], MODULO - 2, MODULO) % MODULO);
}
