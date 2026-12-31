use shared::read_triple;

struct Part {
    from: i64,
    to: i64,
}

impl Part {
    fn ones(&self, value: i64, start: i64, length: i64) -> i64 {
        if value == 0 || start > self.to || start + length - 1 < self.from {
            return 0;
        }
        if length == 1 {
            return value;
        }

        let half = length / 2;
        let middle = start + half;
        let own = if (self.from..=self.to).contains(&middle) { value % 2 } else { 0 };
        self.ones(value / 2, start, half) + own + self.ones(value / 2, middle + 1, half)
    }
}

fn main() {
    let (number, from, to) = read_triple();
    let mut whole = 1;

    while whole <= number {
        whole *= 2;
    }

    println!("{}", Part { from, to }.ones(number, 1, whole - 1));
}
