use shared::read_pair;

const MODULO: i64 = 998_244_353;

fn over(bit: i64, limit: i64, before: i64) -> i64 {
    if bit == limit {
        before
    } else {
        (bit > limit) as i64
    }
}

fn main() {
    let (count, side) = read_pair();
    // The sums of each set of vectors: to the right, to the left, up and down.
    let mut sums = vec![[0; 4]];

    for _ in 0..count {
        let (x, y) = read_pair();
        let own = [x.max(0), (-x).max(0), y.max(0), (-y).max(0)];
        let more: Vec<[i64; 4]> =
            sums.iter().map(|sum| [0, 1, 2, 3].map(|way| sum[way] + own[way])).collect();
        sums.extend(more);
    }

    let [_, b, c, d] = sums[sums.len() - 1].map(|sum| sum + 1);
    let cells = sums[sums.len() - 1].iter().map(|sum| sum + 1).product::<i64>() * 4;
    let mut ways = vec![0; cells as usize];
    ways[0] = 1;

    for place in 0..30 {
        let limit = side >> place & 1;
        let mut next = vec![0; cells as usize];

        for (cell, own) in (0..).zip(&ways).filter(|(_, own)| **own != 0) {
            let carries = [cell / 4 / d / c / b, cell / 4 / d / c % b, cell / 4 / d % c, cell / 4 % d];

            for sum in &sums {
                let [r, l, u, w] = [0, 1, 2, 3].map(|way| carries[way] + sum[way]);

                if r % 2 != l % 2 || u % 2 != w % 2 {
                    continue;
                }

                let wide = over(r % 2, limit, cell % 4 / 2);
                let high = over(u % 2, limit, cell % 2);
                let goal = (((r / 2 * b + l / 2) * c + u / 2) * d + w / 2) * 4 + wide * 2 + high;
                next[goal as usize] = (next[goal as usize] + own) % MODULO;
            }
        }

        ways = next;
    }

    println!("{}", (ways[0] + MODULO - 1) % MODULO);
}
