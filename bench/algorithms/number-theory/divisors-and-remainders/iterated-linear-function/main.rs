use shared::read_ints;

const MODULO: i64 = 1_000_000_007;

#[derive(Clone, Copy)]
struct Linear {
    a: i64,
    b: i64,
}

impl Linear {
    fn at(self, x: i64) -> i64 {
        (self.a * x + self.b) % MODULO
    }

    fn after(self, first: Linear) -> Linear {
        Linear { a: self.a * first.a % MODULO, b: self.at(first.b) }
    }

    fn repeated(self, times: i64) -> Linear {
        if times == 0 {
            return Linear { a: 1, b: 0 };
        }

        let half = self.repeated(times / 2);
        let whole = half.after(half);

        if times % 2 == 0 {
            whole
        } else {
            whole.after(self)
        }
    }
}

fn main() {
    let numbers = read_ints();
    println!("{}", Linear { a: numbers[0], b: numbers[1] }.repeated(numbers[2]).at(numbers[3]));
}
