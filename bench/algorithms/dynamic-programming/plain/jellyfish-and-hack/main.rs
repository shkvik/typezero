use shared::read_pair;

const MODULO: i64 = 1_000_000_007;

/// The permutations by the number of steps are a polynomial; it is found from its values in many points.
struct Counting {
    size: usize,
    degree: usize,
    inverses: Vec<i64>,
}

impl Counting {
    fn new(size: usize) -> Counting {
        let degree = size * (size + 1) / 2;
        let mut inverses = vec![0, 1];

        for index in 2..=degree as i64 + 1 {
            inverses.push((MODULO - MODULO / index) * inverses[(MODULO % index) as usize] % MODULO);
        }

        Counting { size, degree, inverses }
    }

    fn at_least(&self, limit: usize) -> i64 {
        if limit > self.degree {
            return 0;
        }

        let product = self.product();
        let mut scale = self.inverses[1..=self.degree].iter().fold(1, |scale, own| scale * own % MODULO);

        if self.degree % 2 == 1 {
            scale = MODULO - scale;
        }

        let mut total = 0;

        for point in 0..=self.degree {
            let mut coefficient = 0;
            let mut sum = 0;

            for own in product[limit + 1..=self.degree + 1].iter().rev() {
                coefficient = (own + point as i64 * coefficient) % MODULO;
                sum += coefficient;
            }

            total = (total + sum % MODULO * scale % MODULO * self.value_at(point as i64)) % MODULO;

            if point < self.degree {
                scale = scale * (self.degree - point) as i64 % MODULO * self.inverses[point + 1] % MODULO;
                scale = MODULO - scale;
            }
        }

        total
    }

    /// The product of x - point for all the points.
    fn product(&self) -> Vec<i64> {
        let mut product = vec![1];

        for point in 0..=self.degree as i64 {
            let mut before = 0;

            for value in &mut product {
                let own = *value;
                *value = (before + (MODULO - point) * own) % MODULO;
                before = own;
            }

            product.push(before);
        }

        product
    }

    fn value_at(&self, point: i64) -> i64 {
        let mut values = vec![1];
        let mut powered = 1;
        let mut factorial = 1;

        for size in 1..=self.size {
            let mut sum = 0;

            for (own, other) in values.iter().zip(values.iter().rev()) {
                sum += own * other;

                if sum >= 8_000_000_000_000_000_000 {
                    sum %= MODULO;
                }
            }

            powered = powered * point % MODULO;
            factorial = factorial * size as i64 % MODULO;
            values.push(sum % MODULO * powered % MODULO * self.inverses[size] % MODULO);
        }

        values[self.size] * factorial % MODULO
    }
}

fn main() {
    let (size, limit) = read_pair();
    println!("{}", Counting::new(size as usize).at_least(limit as usize));
}
