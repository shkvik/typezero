use shared::read_triple;

const MOST: i64 = 2_000_000_000;

fn choose(all: i64, taken: i64) -> i64 {
    let mut result = 1;

    for index in 0..taken {
        result = result * (all - index) / (index + 1);

        if result > MOST {
            return MOST;
        }
    }

    result
}

/// The prices of the two letters.
struct Prices {
    small: i64,
    large: i64,
}

impl Prices {
    /// For each number of large letters the most small ones and the count of the inner nodes, up to a price.
    fn levels(&self, limit: i64) -> impl Iterator<Item = (i64, i64, i64)> + '_ {
        (0..=limit / self.large).map(move |level| {
            let most = (limit - level * self.large) / self.small;
            (level, most, choose(most + level + 1, level + 1))
        })
    }

    fn nodes(&self, limit: i64) -> i64 {
        let mut count = 0;

        for (_, _, own) in self.levels(limit) {
            count += own;

            if count >= MOST {
                break;
            }
        }

        count
    }

    fn cost(&self, limit: i64) -> i64 {
        let of_level = |(level, most, count): (i64, i64, i64)| {
            let smalls = count * most / (level + 2) * (level + 1) * self.small;
            smalls + count * (level * self.large + self.small + self.large)
        };

        self.levels(limit).map(of_level).sum()
    }
}

fn main() {
    let (letters, zero, one) = read_triple();
    let prices = Prices { small: zero.min(one), large: zero.max(one) };
    let inner = letters - 1;

    if prices.small == 0 {
        println!("{}", prices.large * inner);

        return;
    }

    let mut low = -1;
    let mut high = prices.small * inner + 1;

    while high - low > 1 {
        let middle = low + (high - low) / 2;

        if prices.nodes(middle) <= inner {
            low = middle;
        } else {
            high = middle;
        }
    }

    let (known, whole) = if low >= 0 { (prices.nodes(low), prices.cost(low)) } else { (0, 0) };
    println!("{}", whole + (inner - known) * (low + 1 + prices.small + prices.large));
}
