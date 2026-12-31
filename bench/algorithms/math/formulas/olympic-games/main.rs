use shared::{read_pair, read_triple};

fn root(value: i64) -> i64 {
    if value <= 0 {
        return 0;
    }

    let mut result = (value as f64).sqrt() as i64;

    while result * result > value {
        result -= 1;
    }

    while (result + 1) * (result + 1) <= value {
        result += 1;
    }

    result
}

fn factors_of(size: i64) -> Vec<i64> {
    let mut smallest = vec![0; size as usize + 1];

    for factor in 2..=size {
        if smallest[factor as usize] == 0 {
            for multiple in (factor..=size).step_by(factor as usize) {
                if smallest[multiple as usize] == 0 {
                    smallest[multiple as usize] = factor;
                }
            }
        }
    }

    smallest
}

fn divisors(value: i64, smallest: &[i64]) -> Vec<i64> {
    let mut signed = vec![1];
    let mut rest = value;

    while rest > 1 {
        let factor = smallest[rest as usize];

        for index in 0..signed.len() {
            signed.push(-signed[index] * factor);
        }

        while rest % factor == 0 {
            rest /= factor;
        }
    }

    signed
}

fn main() {
    let (height, width) = read_pair();
    let (shortest, longest, modulo) = read_triple();
    let smallest = factors_of(height);
    let mut total = 0;

    if shortest <= 1 {
        total = ((height + 1) * width + (width + 1) * height) % modulo;
    }

    for step in 1..=height.min(longest) {
        let most = width.min(root(longest * longest - step * step));
        let least = root(shortest * shortest - step * step - 1) + 1;
        let from = if shortest <= step { 1 } else { least };
        let mut sum = 0;

        for signed in divisors(step, &smallest) {
            let divisor = signed.abs();
            let low = (from + divisor - 1) / divisor;
            let high = most / divisor;

            if low > high {
                continue;
            }

            let count = high - low + 1;
            let part = count * (width + 1) - divisor * (low + high) * count / 2;
            sum += signed.signum() * part;
        }

        total = (total + 2 * (sum % modulo * (height + 1 - step))) % modulo;
    }

    println!("{}", total % modulo);
}
