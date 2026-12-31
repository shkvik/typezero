use shared::read_int;

fn main() {
    let size = read_int() as usize;
    let mut smallest = vec![0; size + 1];
    let mut totient = vec![0; size + 1];
    let mut counts = vec![0; size + 1];
    let mut primes: Vec<usize> = Vec::new();
    let mut near = 0;
    let mut linked = 0i64;

    for number in 2..=size {
        if smallest[number] == 0 {
            smallest[number] = number;
            totient[number] = number - 1;
            primes.push(number);
        }

        let own = smallest[number];

        for prime in &primes {
            let product = prime * number;

            if *prime > own || product > size {
                break;
            }

            smallest[product] = *prime;
            totient[product] = totient[number] * if *prime == own { *prime } else { prime - 1 };
        }

        near += (number - 1 - totient[number]) as i64;

        if own != number || 2 * number <= size {
            counts[own] += 1;
            linked += 1;
        }
    }

    let mut sums = vec![0];

    for number in 1..=size {
        sums.push(sums[number - 1] + counts[number]);
    }

    let mut close: i64 = 0;

    for prime in 2..=size {
        close += counts[prime] * sums[size / prime];

        if prime * prime <= size {
            close -= counts[prime];
        }
    }

    close /= 2;
    let pairs = linked * (linked - 1) / 2;
    println!("{}", near + 2 * (close - near) + 3 * (pairs - close));
}
