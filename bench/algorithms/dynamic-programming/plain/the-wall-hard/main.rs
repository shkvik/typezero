use shared::{power, read_triple};

const MODULO: i64 = 1_000_003;

/// The even or the odd coefficients of a product.
fn product(one: &[i64], other: &[i64], shift: usize) -> Vec<i64> {
    let mut result = vec![0; (one.len() + other.len()) / 2];

    for (first, own) in one.iter().enumerate() {
        for (second, value) in other.iter().enumerate().skip((first + shift) % 2).step_by(2) {
            let place = &mut result[(first + second) / 2];
            *place = (*place + own * value) % MODULO;
        }
    }

    result
}

fn main() {
    let (width, widest, highest) = read_triple();
    // The walls of each width are a fraction of two polynomials.
    let mut upper = vec![1];
    let mut lower = vec![1];
    let mut ways = 1;

    for _ in 0..=widest {
        lower.push(MODULO - ways);
        ways = ways * highest % MODULO;
    }

    let mut left = width + 1;

    while left > 0 {
        let mirror: Vec<i64> = lower
            .iter()
            .enumerate()
            .map(|(index, value)| if index % 2 == 0 { *value } else { MODULO - value })
            .collect();
        upper = product(&upper, &mirror, left as usize % 2);
        lower = product(&lower, &mirror, 0);
        left /= 2;
    }

    println!("{}", upper[0] * power(lower[0], MODULO - 2, MODULO) % MODULO);
}
