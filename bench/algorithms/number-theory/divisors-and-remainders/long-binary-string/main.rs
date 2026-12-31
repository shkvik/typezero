use shared::read_text;
use std::collections::HashMap;

/// Polynomials over two values, each bit is a coefficient, taken modulo one of them.
struct Field {
    polynomial: i64,
    degree: u32,
}

impl Field {
    fn shifted(&self, value: i64) -> i64 {
        let next = value << 1;

        if next >> self.degree & 1 == 1 {
            next ^ self.polynomial
        } else {
            next
        }
    }

    fn multiply(&self, first: i64, second: i64) -> i64 {
        (0..=self.degree).rev().fold(0, |result, bit| self.shifted(result) ^ (first * (second >> bit & 1)))
    }
}

/// The first power of x that gives 1: small steps are kept, then giant ones look for them.
fn order_of(polynomial: i64) -> i64 {
    const STEPS: i64 = 1 << 18;

    if polynomial == 1 {
        return 1;
    }

    let field = Field { polynomial, degree: polynomial.ilog2() };
    let mut small = HashMap::new();
    let mut value = 1;

    for step in 0..STEPS {
        small.insert(value, step);
        value = field.shifted(value);
    }

    let giant = value;
    let mut step = 1;

    loop {
        if let Some(back) = small.get(&value) {
            return step * STEPS - back;
        }

        value = field.multiply(value, giant);
        step += 1;
    }
}

fn main() {
    let text = read_text();
    let Some(first) = text.find('1') else {
        println!("-1");

        return;
    };

    let last = text.rfind('1').unwrap();
    let polynomial = i64::from_str_radix(&text[first..=last], 2).unwrap();
    let place = first as i64 + 1;
    println!("{place} {}", place + order_of(polynomial));
}
