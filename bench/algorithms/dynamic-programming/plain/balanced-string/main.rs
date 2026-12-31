use shared::read_text;

fn main() {
    let text = read_text();
    let bits = text.trim().as_bytes();
    let noughts = bits.iter().filter(|bit| **bit == b'0').count();
    let goal = noughts * (bits.len() - noughts) / 2;
    // The changed letters by the count of noughts and by the pairs of a nought before a one.
    let mut costs = vec![vec![1000; goal + 1]; noughts + 1];
    costs[0][0] = 0;

    for bit in bits {
        let mut next = vec![vec![1000; goal + 1]; noughts + 1];

        for count in 0..=noughts {
            for pairs in 0..=goal {
                let cost = costs[count][pairs];

                if count < noughts {
                    next[count + 1][pairs] = next[count + 1][pairs].min(cost + (*bit == b'1') as i64);
                }
                if pairs + count <= goal {
                    next[count][pairs + count] = next[count][pairs + count].min(cost + (*bit == b'0') as i64);
                }
            }
        }

        costs = next;
    }

    println!("{}", costs[noughts][goal] / 2);
}
