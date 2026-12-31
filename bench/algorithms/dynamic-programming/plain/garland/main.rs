use shared::{read_int, read_ints};

const NEVER: i64 = 1_000_000;

fn main() {
    read_int();
    let bulbs = read_ints();
    let evens = bulbs.len() / 2;
    // The least complexity by the parity of the last bulb and the number of even ones.
    let mut best = [vec![NEVER; evens + 1], vec![NEVER; evens + 1]];
    best[0][0] = 0;
    best[1][0] = 0;

    for bulb in &bulbs {
        let mut next = [vec![NEVER; evens + 1], vec![NEVER; evens + 1]];

        for parity in (0..2).filter(|parity| *bulb == 0 || bulb % 2 == *parity as i64) {
            for used in 1 - parity..=evens {
                let before = used + parity - 1;
                next[parity][used] = best[parity][before].min(best[1 - parity][before] + 1);
            }
        }

        best = next;
    }

    println!("{}", best[0][evens].min(best[1][evens]));
}
