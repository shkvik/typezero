use shared::read_words;

#[derive(Clone, Copy)]
struct Key {
    sign: i64,
    size: f64,
}

impl Key {
    /// The logarithm of the logarithm of base^exponent, with a sign for a base below 1.
    fn new(base: f64, exponent: f64) -> Key {
        if base == 1.0 {
            return Key { sign: 0, size: 0.0 };
        }

        let size = exponent + base.ln().abs().ln();

        if base > 1.0 {
            Key { sign: 1, size }
        } else {
            Key { sign: -1, size: -size }
        }
    }

    fn is_less(self, other: Key) -> bool {
        self.sign < other.sign || (self.sign == other.sign && self.size + 1e-11 < other.size)
    }
}

fn main() {
    let numbers: Vec<f64> = read_words().iter().map(|word| word.parse().unwrap()).collect();
    let (x, y, z) = (numbers[0], numbers[1], numbers[2]);
    let tower = |base: f64, middle: f64, top: f64| Key::new(base, top * middle.ln());
    let product = |base: f64, one: f64, other: f64| Key::new(base, one.ln() + other.ln());
    let powers = [
        ("x^y^z", tower(x, y, z)),
        ("x^z^y", tower(x, z, y)),
        ("(x^y)^z", product(x, y, z)),
        ("(x^z)^y", product(x, z, y)),
        ("y^x^z", tower(y, x, z)),
        ("y^z^x", tower(y, z, x)),
        ("(y^x)^z", product(y, x, z)),
        ("(y^z)^x", product(y, z, x)),
        ("z^x^y", tower(z, x, y)),
        ("z^y^x", tower(z, y, x)),
        ("(z^x)^y", product(z, x, y)),
        ("(z^y)^x", product(z, y, x)),
    ];
    let best = powers.iter().find(|(_, key)| !powers.iter().any(|(_, other)| key.is_less(*other)));
    println!("{}", best.unwrap().0);
}
