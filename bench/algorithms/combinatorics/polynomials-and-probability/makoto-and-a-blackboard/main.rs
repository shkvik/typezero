use shared::{power, read_pair};

const MODULO: i64 = 1_000_000_007;

fn expected(prime: i64, count: i64, steps: i64) -> i64 {
    let mut values = vec![1];

    for index in 0..count as usize {
        values.push(values[index] * (prime % MODULO) % MODULO);
    }

    let shares: Vec<i64> = (1..=count + 1).map(|own| power(own, MODULO - 2, MODULO)).collect();

    for _ in 0..steps {
        let mut sum = 0;

        for (value, share) in values.iter_mut().zip(&shares) {
            sum = (sum + *value) % MODULO;
            *value = sum * share % MODULO;
        }
    }

    values[count as usize]
}

fn main() {
    let (number, steps) = read_pair();
    let mut rest = number;
    let mut answer = 1;
    let mut factor = 2;

    while factor * factor <= rest {
        let mut count = 0;

        while rest % factor == 0 {
            rest /= factor;
            count += 1;
        }
        if count > 0 {
            answer = answer * expected(factor, count, steps) % MODULO;
        }

        factor += 1;
    }
    if rest > 1 {
        answer = answer * expected(rest, 1, steps) % MODULO;
    }

    println!("{answer}");
}
