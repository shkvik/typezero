use shared::read_text;
use std::collections::HashMap;

const DIGITS: usize = 52;

/// A number of up to 52 decimal digits, the highest one first.
type Number = [i8; DIGITS];

fn minus(one: &Number, other: &Number) -> Number {
    let mut result = [0; DIGITS];
    let mut borrow = 0;

    for place in (0..DIGITS).rev() {
        let value = one[place] - other[place] - borrow;
        borrow = (value < 0) as i8;
        result[place] = value + 10 * borrow;
    }

    result
}

/// The fewest ones for a number, if the numbers of ones are not longer than so many digits.
fn ones(number: Number, size: usize, known: &mut HashMap<(usize, Number), i64>) -> i64 {
    if size == 1 {
        return number[DIGITS - 2] as i64 * 10 + number[DIGITS - 1] as i64;
    }
    if let Some(ready) = known.get(&(size, number)) {
        return *ready;
    }

    let mut unit = [0; DIGITS];
    unit[DIGITS - size..].fill(1);
    let mut rest = number;
    let mut count = 0;

    while rest >= unit {
        rest = minus(&rest, &unit);
        count += 1;
    }

    let own = size as i64;
    let under = count * own + ones(rest, size - 1, known);
    let best = under.min((count + 1) * own + ones(minus(&unit, &rest), size - 1, known));
    known.insert((size, number), best);
    best
}

fn main() {
    let mut number = [0; DIGITS];

    for (place, digit) in read_text().trim().bytes().rev().enumerate() {
        number[DIGITS - 1 - place] = (digit - b'0') as i8;
    }

    println!("{}", ones(number, DIGITS - 1, &mut HashMap::new()));
}
