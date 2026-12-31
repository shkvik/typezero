use shared::read_pair;

const MODULO: i64 = 1_000_000_007;

/// The product of polynomials where x^split = x^(split - 1) + 1.
fn product(one: &[i64], other: &[i64]) -> Vec<i64> {
    let split = one.len();
    let mut wide = vec![0; 2 * split];

    for (i, a) in one.iter().enumerate() {
        for (j, b) in other.iter().enumerate() {
            wide[i + j] = (wide[i + j] + a * b) % MODULO;
        }
    }

    for degree in (split..2 * split).rev() {
        let value = wide[degree];
        wide[degree - 1] = (wide[degree - 1] + value) % MODULO;
        wide[degree - split] = (wide[degree - split] + value) % MODULO;
    }

    wide.truncate(split);
    wide
}

fn main() {
    let (space, split) = read_pair();
    let mut square = vec![0; split as usize];
    let mut result = square.clone();
    square[1] = 1;
    result[0] = 1;
    let mut left = space;

    while left > 0 {
        if left % 2 == 1 {
            result = product(&result, &square);
        }

        square = product(&square, &square);
        left /= 2;
    }

    println!("{}", result.iter().sum::<i64>() % MODULO);
}
