use shared::{read_ints, read_pair};

const MODULO: i64 = 998_244_353;

fn main() {
    let (size, _) = read_pair();
    let mut digits = read_ints();
    digits.sort();
    let half = size / 2;
    let steps: Vec<i64> = digits[1..].iter().map(|digit| digit - digits[0]).collect();
    let most = half * steps.last().unwrap_or(&0);
    // The coefficients of a power of a polynomial, each one from the ones before it.
    let mut inverses = vec![0, 1];
    let mut counts = vec![1];
    let mut total = 1;

    for sum in 1..=most {
        if sum > 1 {
            inverses.push((MODULO - MODULO / sum) * inverses[(MODULO % sum) as usize] % MODULO);
        }

        let mut value = 0;

        for step in steps.iter().filter(|step| **step <= sum) {
            value = (value + (half * step - (sum - step)) * counts[(sum - step) as usize]) % MODULO;
        }

        value = value.rem_euclid(MODULO) * inverses[sum as usize] % MODULO;
        counts.push(value);
        total = (total + value * value) % MODULO;
    }

    println!("{total}");
}
