use shared::read_int;

fn root(value: i64) -> i64 {
    let mut result = (value as f64).sqrt() as i64;

    while result * result > value {
        result -= 1;
    }

    result
}

fn main() {
    let most = read_int();
    let middle = root(most);
    let size = middle as usize + 1;
    let mut small: Vec<i64> = (0..=middle).map(|value| (value - 1).max(0)).collect();
    let mut large = vec![0; size];

    for value in 1..size {
        large[value] = most / value as i64 - 1;
    }

    let mut primes = Vec::new();

    for prime in 2..=middle {
        let before = small[prime as usize - 1];

        if small[prime as usize] == before {
            continue;
        }

        primes.push(prime);
        let square = prime * prime;

        if square > most {
            continue;
        }

        let rest = most / prime;

        for part in 1..=middle.min(most / square) {
            let own = part * prime;
            let lower = if own <= middle { large[own as usize] } else { small[(rest / part) as usize] };
            large[part as usize] += before - lower;
        }

        for value in (square..=middle).rev() {
            small[value as usize] += before - small[(value / prime) as usize];
        }
    }

    let mut total = 0;

    for (prime, index) in primes.iter().zip(0..) {
        if prime * prime * prime <= most {
            total += 1;
        }

        total += large[*prime as usize] - index - 1;
    }

    println!("{total}");
}
