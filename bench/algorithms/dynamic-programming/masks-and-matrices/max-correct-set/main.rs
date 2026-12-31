use shared::read_triple;

fn main() {
    let (size, x, y) = read_triple();
    let period = x + y;
    let full = (1usize << x.max(y)) - 1;
    let blocked = 1 << (x - 1) | 1 << (y - 1);
    // The best set of a period by the last numbers of it; -1 if it can not be.
    let mut best = vec![-1; full + 1];
    best[0] = 0;

    for place in 0..period {
        let gain = (size / period + (place < size % period) as i64) as i32;
        let mut next = vec![-1; full + 1];

        for (mask, value) in best.iter().enumerate().filter(|(_, value)| **value >= 0) {
            let moved = mask << 1 & full;
            next[moved] = next[moved].max(*value);

            if mask & blocked == 0 {
                next[moved | 1] = next[moved | 1].max(value + gain);
            }
        }

        best = next;
    }

    println!("{}", best.iter().max().unwrap());
}
