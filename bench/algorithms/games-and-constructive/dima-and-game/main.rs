use shared::read_pair;

const MODULO: i64 = 1_000_000_007;

/// The gaps up to an end that have one Grundy number.
struct Range {
    from: i64,
    to: i64,
    nimber: usize,
}

fn main() {
    let (count, limit) = read_pair();
    let mut ranges = vec![Range { from: 1, to: 2, nimber: 0 }];
    let (mut first, mut second) = (0, 0);
    let mut gap = 3;

    while gap < limit {
        while ranges[first].to < gap / 3 {
            first += 1;
        }

        while ranges[second].to < gap - gap / 3 {
            second += 1;
        }

        let (one, other) = (&ranges[first], &ranges[second]);
        let to = gap.max((3 * one.to + 2).min(3 * other.to / 2));
        let nimber = (0..3).find(|value| *value != one.nimber && *value != other.nimber).unwrap();
        let last = ranges.len() - 1;

        if ranges[last].nimber == nimber {
            ranges[last].to = to;
        } else {
            ranges.push(Range { from: gap, to, nimber });
        }

        gap = to + 1;
    }

    let mut totals = [0; 3];

    for range in &ranges {
        let low = limit - range.to.min(limit - 1);
        let high = limit - range.from;

        if low <= high {
            totals[range.nimber] += (low + high) * (high - low + 1) / 2 % MODULO;
        }
    }

    let mut ways = [1, 0, 0, 0];

    for _ in 0..count {
        let mut next = [0; 4];

        for (state, own) in ways.iter().enumerate() {
            for (nimber, total) in totals.iter().enumerate() {
                next[state ^ nimber] = (next[state ^ nimber] + own * (total % MODULO)) % MODULO;
            }
        }

        ways = next;
    }

    println!("{}", (ways[1] + ways[2] + ways[3]) % MODULO);
}
