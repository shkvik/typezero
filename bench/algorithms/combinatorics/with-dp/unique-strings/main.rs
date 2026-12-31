use shared::{power, read_triple, Factorials};

const MODULO: i64 = 1_000_000_007;

struct Counting {
    /// The run of ones that is needed and the ones that there can be at all.
    block: i64,
    most: i64,
    factorials: Factorials,
}

fn common(a: i64, b: i64) -> i64 {
    if b == 0 {
        a
    } else {
        common(b, a % b)
    }
}

impl Counting {
    fn short_runs(&self, ones: i64, zeros: i64) -> i64 {
        let mut ways = 0;

        for over in (0..=zeros).take_while(|over| over * self.block <= ones) {
            let left = ones - over * self.block + zeros - 1;
            let part = self.factorials.choose(zeros, over) * self.factorials.choose(left, zeros - 1) % MODULO;
            ways += if over % 2 == 0 { part } else { MODULO - part };
        }

        ways % MODULO
    }

    fn with_run(&self, period: i64, times: i64) -> i64 {
        let mut total = 0;

        for ones in (0..=period).take_while(|ones| ones * times <= self.most) {
            if ones == period {
                total += 1;
                continue;
            }

            let zeros = period - ones;
            let marked = period * power(zeros, MODULO - 2, MODULO) % MODULO;
            total += self.factorials.choose(period, ones) - marked * self.short_runs(ones, zeros) % MODULO
                + MODULO;
        }

        total % MODULO
    }
}

fn main() {
    let (length, block, added) = read_triple();
    let counting =
        Counting { block, most: block + added, factorials: Factorials::new(2 * length + 1, MODULO) };
    let mut total = 0;

    for period in (1..=length).filter(|period| length % period == 0) {
        let times = length / period;
        let turns = (1..=times).filter(|turn| common(*turn, times) == 1).count() as i64;
        total = (total + counting.with_run(period, times) * turns) % MODULO;
    }

    println!("{}", total * power(length, MODULO - 2, MODULO) % MODULO);
}
