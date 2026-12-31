use shared::read_pair;
use std::collections::HashMap;

const MOST: usize = 100_000;

fn main() {
    let (number, steps) = read_pair();
    let mut divisors = Vec::new();

    for divisor in (1..).take_while(|divisor| divisor * divisor <= number) {
        if number % divisor == 0 {
            divisors.push(divisor);

            if divisor * divisor != number {
                divisors.push(number / divisor);
            }
        }
    }

    divisors.sort();
    let mut found: Vec<i64> = Vec::new();

    if number > 1 && steps >= MOST as i64 {
        found.resize(MOST, 1);
    }

    // The numbers that are being unfolded: how many steps are left and which divisor goes next.
    let mut known: HashMap<i64, Vec<i64>> = HashMap::new();
    let mut stack = vec![(number, steps, 0)];

    while let Some((value, left, next)) = stack.pop() {
        if found.len() == MOST {
            break;
        }
        if left == 0 || value == 1 {
            found.push(value);
            continue;
        }

        let own = || divisors.iter().copied().filter(|divisor| value % divisor == 0).collect();

        if let Some(divisor) = known.entry(value).or_insert_with(own).get(next) {
            stack.push((value, left, next + 1));
            stack.push((*divisor, left - 1, 0));
        }
    }

    println!("{}", found.iter().map(i64::to_string).collect::<Vec<_>>().join(" "));
}
