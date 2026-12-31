use shared::{power, read_pair, Factorials};

const MODULO: i64 = 1_000_000_007;
const PRIMES: [i64; 3] = [998_244_353, 167_772_161, 469_762_049];

/// The number theoretic transform; 3 is a primitive root of all the primes.
fn transform(values: &mut [i64], root: i64, prime: i64) {
    let size = values.len();
    let bits = size.trailing_zeros();

    for index in 1..size {
        let reversed = index.reverse_bits() >> (usize::BITS - bits);

        if index < reversed {
            values.swap(index, reversed);
        }
    }

    let mut half = 1;

    while half < size {
        let step = power(root, (prime - 1) / (half as i64 * 2), prime);

        for block in values.chunks_exact_mut(half * 2) {
            let (low, high) = block.split_at_mut(half);
            let mut factor = 1;

            for (even, odd) in low.iter_mut().zip(high) {
                let own = *odd * factor % prime;
                *odd = (*even - own + prime) % prime;
                *even = (*even + own) % prime;
                factor = factor * step % prime;
            }
        }

        half *= 2;
    }
}

fn multiply(first: &[i64], second: &[i64], size: usize, prime: i64) -> Vec<i64> {
    let spectrum = |list: &[i64]| {
        let mut values: Vec<i64> = list.iter().map(|value| value % prime).collect();
        values.resize(size, 0);
        transform(&mut values, 3, prime);
        values
    };

    let mut result: Vec<i64> =
        spectrum(first).iter().zip(spectrum(second)).map(|(value, other)| value * other % prime).collect();
    transform(&mut result, power(3, prime - 2, prime), prime);
    let inverse = power(size as i64, prime - 2, prime);
    result.iter().map(|value| value * inverse % prime).collect()
}

/// The exact products are found from their rests modulo three primes.
fn convolved(first: &[i64], second: &[i64]) -> Vec<i64> {
    let size = (first.len() + second.len()).next_power_of_two();
    let [one, two, three] = PRIMES;
    let parts = PRIMES.map(|prime| multiply(first, second, size, prime));
    let inverse_two = power(one, two - 2, two);
    let inverse_three = power(one * two % three, three - 2, three);
    (0..first.len())
        .map(|index| {
            let a = parts[0][index];
            let b = (parts[1][index] - a).rem_euclid(two) * inverse_two % two;
            let low = a + b * one;
            let c = (parts[2][index] - low).rem_euclid(three) * inverse_three % three;
            (low + c * (one * two % MODULO)) % MODULO
        })
        .collect()
}

/// The sequences of both lengths, one after the other.
fn join(first: &[i64], second: &[i64], steps: i64) -> Vec<i64> {
    let shift = power(2, steps, MODULO);
    let mut factor = 1;
    let mut scaled = Vec::new();

    for value in first {
        scaled.push(value * factor % MODULO);
        factor = factor * shift % MODULO;
    }

    convolved(&scaled, second)
}

fn main() {
    let (length, bits) = read_pair();

    if length > bits {
        println!("0");

        return;
    }

    let factorials = Factorials::new(bits, MODULO);
    let mut single: Vec<i64> =
        (0..=bits).map(|index| power(factorials.of(index), MODULO - 2, MODULO)).collect();
    single[0] = 0;
    let mut current = single.clone();
    let mut steps = 1;

    for bit in (0..length.ilog2()).rev() {
        current = join(&current, &current, steps);
        steps *= 2;

        if length >> bit & 1 == 1 {
            current = join(&current, &single, 1);
            steps += 1;
        }
    }

    let total = (0..)
        .zip(&current)
        .fold(0, |total, (index, value)| (total + value * factorials.arrange(bits, index)) % MODULO);
    println!("{total}");
}
