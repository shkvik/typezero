use shared::read_ints;

struct Mix {
    cold: i64,
    hot: i64,
    extra: i64,
}

impl Mix {
    fn total(&self) -> i64 {
        self.cold + self.hot
    }

    fn is_better(&self, other: &Mix) -> bool {
        let difference = self.extra * other.total() - other.extra * self.total();
        difference < 0 || (difference == 0 && self.total() > other.total())
    }
}

fn best(t1: i64, t2: i64, x1: i64, x2: i64, t0: i64) -> Mix {
    let below = t0 - t1;
    let above = t2 - t0;

    if below == 0 {
        return Mix { cold: x1, hot: if above == 0 { x2 } else { 0 }, extra: 0 };
    }

    let mut found = Mix { cold: 0, hot: x2, extra: above * x2 };

    if above == 0 {
        return found;
    }

    for cold in 1..=x1 {
        let hot = (cold * below + above - 1) / above;

        if hot > x2 {
            break;
        }

        let mix = Mix { cold, hot, extra: above * hot - below * cold };

        if mix.is_better(&found) {
            found = mix;
        }
    }

    found
}

fn main() {
    let numbers = read_ints();
    let mix = best(numbers[0], numbers[1], numbers[2], numbers[3], numbers[4]);
    println!("{} {}", mix.cold, mix.hot);
}
