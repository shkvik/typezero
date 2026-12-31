use shared::read_triple;

fn moves(first: i64, second: i64, wanted: i64) -> i64 {
    let mut low = first.min(second);
    let mut high = first.max(second);

    if high >= wanted {
        return 0;
    }
    if high <= 0 {
        return -1;
    }

    let mut count = if low < 0 { (high - 1 - low) / high } else { 0 };
    low += count * high;

    while low.max(high) < wanted {
        if low < high {
            low += high;
        } else {
            high += low;
        }

        count += 1;
    }

    count
}

fn main() {
    let (first, second, wanted) = read_triple();
    println!("{}", moves(first, second, wanted));
}
