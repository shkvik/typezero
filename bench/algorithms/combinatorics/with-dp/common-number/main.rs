use shared::read_pair;

/// How many numbers have the value on their paths.
fn paths(size: i64, value: i64) -> i64 {
    let mut low = value;
    let mut high = value | 1;
    let mut count = 0;

    while low <= size {
        count += size.min(high) - low + 1;
        low *= 2;
        high = 2 * high + 1;
    }

    count
}

fn largest(size: i64, wanted: i64, parity: i64) -> i64 {
    let mut low = 0;
    let mut high = size / 2 + 1;

    while high - low > 1 {
        let middle = (low + high) / 2;

        if paths(size, 2 * middle + parity) >= wanted {
            low = middle;
        } else {
            high = middle;
        }
    }

    2 * low + parity
}

fn main() {
    let (size, wanted) = read_pair();
    // An even number begins with itself and the next one, an odd one only with itself.
    println!("{}", largest(size, wanted, 0).max(largest(size, wanted, 1)));
}
