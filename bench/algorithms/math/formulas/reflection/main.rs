use shared::read_pair;

fn weight(number: i64) -> i64 {
    let mut unit = 1;

    while unit <= number {
        unit *= 10;
    }

    number * (unit - 1 - number)
}

fn main() {
    let (low, high) = read_pair();
    let mut best = weight(low).max(weight(high));
    let mut unit = 10;

    while unit <= 10_000_000_000 {
        let middle = unit / 2;

        if middle >= low && middle <= high {
            best = best.max(weight(middle));
        }

        unit *= 10;
    }

    println!("{best}");
}
