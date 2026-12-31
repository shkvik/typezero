use shared::{read_pair, Factorials};

const MODULO: i64 = 1_000_000_007;

fn main() {
    let (size, wanted) = read_pair();
    let factorials = Factorials::new(size, MODULO);
    let length = size as usize;
    // The ways to fill some good places; bit 1 of a state is the value of the place, bit 0 is the next one.
    let mut ways = vec![vec![0; length + 2]; 4];
    ways[0][0] = 1;

    for place in 1..=length {
        let mut next = vec![vec![0; length + 2]; 4];

        for (state, counts) in ways.iter().enumerate() {
            let shifted = (state & 1) * 2;

            for (good, count) in counts.iter().enumerate().take(place) {
                next[shifted][good] = (next[shifted][good] + count) % MODULO;

                if place > 1 && state & 2 == 0 {
                    next[shifted][good + 1] = (next[shifted][good + 1] + count) % MODULO;
                }
                if place < length {
                    next[shifted + 1][good + 1] = (next[shifted + 1][good + 1] + count) % MODULO;
                }
            }
        }

        ways = next;
    }

    let mut result = 0;

    for good in wanted..=size {
        let chosen: i64 = ways.iter().map(|counts| counts[good as usize]).sum();
        let part =
            chosen % MODULO * factorials.of(size - good) % MODULO * factorials.choose(good, wanted) % MODULO;
        result += if (good - wanted) % 2 == 0 { part } else { MODULO - part };
    }

    println!("{}", result % MODULO);
}
