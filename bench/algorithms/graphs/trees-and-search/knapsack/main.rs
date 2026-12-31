use shared::{read_int, read_ints};

const WHOLE: i64 = 840;

fn main() {
    let limit = read_int();
    // The most whole blocks of one weight that are left for each sum of the others.
    let mut most = vec![-1; WHOLE as usize * 8 + 1];
    most[0] = 0;

    for (weight, count) in (1..).zip(read_ints()) {
        let whole = WHOLE / weight;
        let mut next = vec![-1; most.len()];

        for (sum, blocks) in (0..).zip(&most).filter(|(_, blocks)| **blocks >= 0) {
            for taken in 0..whole.min(count + 1) {
                let place = (sum + taken * weight) as usize;
                next[place] = next[place].max(blocks + (count - taken) / whole);
            }
        }

        most = next;
    }

    let sums = (0..=limit).zip(&most).filter(|(_, blocks)| **blocks >= 0);
    let best = sums.map(|(sum, blocks)| sum + (*blocks).min((limit - sum) / WHOLE) * WHOLE).max();
    println!("{}", best.unwrap());
}
