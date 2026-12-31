use shared::read_pair;

struct Table {
    whole: i64,
    closed: i64,
    wide: i64,
}

impl Table {
    /// The holes on the two other sides that give an obtuse angle with a hole on the first one.
    fn pairs(&self, place: i64) -> i64 {
        let rest = self.whole - place;
        let most = 3 * place * rest - 1;
        let mut middle = (most as f64).sqrt() as i64;

        while middle * middle > most {
            middle -= 1;
        }

        while (middle + 1) * (middle + 1) <= most {
            middle += 1;
        }

        let (first_low, first_high) = (place + self.closed + 1, middle.min(place + self.wide));
        let (second_low, second_high) = (rest + self.closed + 1, rest + self.wide);
        let full = first_high.min(most / second_high);
        let mut count = (full - first_low + 1).max(0) * (second_high - second_low + 1);

        for first in first_low.max(full + 1)..=first_high {
            let last = most / first;

            if last < second_low {
                break;
            }

            count += last - second_low + 1;
        }

        let start = first_low.max(middle + 1);

        for second in second_low..=middle.min(second_high) {
            let last = (most / second).min(place + self.wide);

            if last < start {
                break;
            }

            count += last - start + 1;
        }

        count
    }
}

fn main() {
    let (holes, closed) = read_pair();
    let table = Table { whole: holes + 1, closed, wide: holes - closed };
    let mut total = 0;

    for place in closed + 1..=table.wide.min(table.whole / 2) {
        total += table.pairs(place) * if 2 * place == table.whole { 1 } else { 2 };
    }

    println!("{}", 3 * total);
}
