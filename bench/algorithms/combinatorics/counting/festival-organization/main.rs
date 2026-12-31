use shared::{power, read_triple, Factorials};

const MODULO: i64 = 1_000_000_007;

/// The number a + b * sqrt(5).
#[derive(Clone, Copy, PartialEq)]
struct Surd {
    a: i64,
    b: i64,
}

const ONE: Surd = Surd { a: 1, b: 0 };

impl Surd {
    fn times(self, other: Surd) -> Surd {
        let a = self.a * other.a + self.b * other.b % MODULO * 5;
        let b = self.a * other.b + self.b * other.a;
        Surd { a: a % MODULO, b: b % MODULO }
    }

    fn minus(self, other: Surd) -> Surd {
        Surd { a: (self.a - other.a + MODULO) % MODULO, b: (self.b - other.b + MODULO) % MODULO }
    }

    fn scaled(self, factor: i64) -> Surd {
        Surd { a: self.a * factor % MODULO, b: self.b * factor % MODULO }
    }

    fn powered(self, exponent: i64) -> Surd {
        let mut result = ONE;
        let mut square = self;
        let mut left = exponent;

        while left > 0 {
            if left % 2 == 1 {
                result = result.times(square);
            }

            square = square.times(square);
            left /= 2;
        }

        result
    }

    fn inverse(self) -> Surd {
        let norm = (self.a * self.a - self.b * self.b % MODULO * 5).rem_euclid(MODULO);
        Surd { a: self.a, b: (MODULO - self.b) % MODULO }.scaled(power(norm, MODULO - 2, MODULO))
    }
}

fn series_sum(ratio: Surd, from: i64, to: i64) -> Surd {
    if ratio == ONE {
        return Surd { a: (to - from + 1) % MODULO, b: 0 };
    }

    ratio.powered(to + 1).minus(ratio.powered(from)).times(ratio.minus(ONE).inverse())
}

/// The coefficients of x * (x - 1) * ... with so many factors.
fn falling_factorial(count: i64) -> Vec<i64> {
    let mut terms = vec![1];

    for step in 0..count {
        let mut next = vec![0; terms.len() + 1];

        for (index, term) in terms.iter().enumerate() {
            next[index + 1] = (next[index + 1] + term) % MODULO;
            next[index] = (next[index] + term * (MODULO - step)) % MODULO;
        }

        terms = next;
    }

    terms
}

fn main() {
    let (count, from, to) = read_triple();
    let factorials = Factorials::new(count, MODULO);
    let half = (MODULO + 1) / 2;
    let phi = Surd { a: half, b: half };
    let psi = Surd { a: half, b: MODULO - half };
    let root = Surd { a: 0, b: 1 }.inverse();
    let mut total = 0;

    for (degree, factor) in (0..).zip(falling_factorial(count)) {
        let mut sum = Surd { a: 0, b: 0 };

        for first in 0..=degree {
            let ratio = phi.powered(first).times(psi.powered(degree - first));
            let choices = factorials.choose(degree, first);
            let minus = if (degree - first) % 2 == 0 { MODULO - choices } else { choices };
            sum = sum.minus(series_sum(ratio, from + 2, to + 2).scaled(minus));
        }

        total = (total + factor * sum.times(root.powered(degree)).a) % MODULO;
    }

    println!("{}", total * power(factorials.of(count), MODULO - 2, MODULO) % MODULO);
}
