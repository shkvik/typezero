use shared::read_pair;

fn choose(all: i64, taken: i64) -> i64 {
    if taken < 0 || taken > all {
        return 0;
    }

    (1..=taken).fold(1, |ways, index| ways * (all - index + 1) / index)
}

/// The numbers up to the limit whose successors have so many ones.
fn numbers(limit: i64, ones: i64) -> i64 {
    let end = limit + 2;
    let mut left = ones;
    let mut count = 0;

    for bit in (0..=42).rev() {
        if end >> bit & 1 == 1 {
            count += choose(bit, left);
            left -= 1;
        }
    }

    count
}

fn main() {
    let (limit, sum) = read_pair();
    let count = if sum.count_ones() == 1 { numbers(limit, sum.trailing_zeros() as i64 + 1) } else { 0 };
    println!("{}", if sum == 1 { count - 1 } else { count });
}
