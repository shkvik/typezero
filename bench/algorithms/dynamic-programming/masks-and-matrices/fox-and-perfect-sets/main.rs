use shared::read_int;

const MODULO: i64 = 1_000_000_007;

fn main() {
    let most = read_int();
    // The spaces of each rank: those whose largest number is equal to the start of the limit, and the smaller ones.
    let mut ranks = vec![(1, 0)];

    for bit in (0..30).rev() {
        let is_one = most >> bit & 1 == 1;
        let mut next = Vec::new();

        for rank in 0..=ranks.len() {
            let (tight, loose) = ranks.get(rank).copied().unwrap_or((0, 0));
            let lower = if rank > 0 { ranks[rank - 1] } else { (0, 0) };
            let odd = if rank > 0 { 1 << (rank - 1) } else { 0 };
            let even = if rank > 0 { odd } else { 1 };
            let loose = loose * (even + odd) + lower.1;
            next.push(if is_one {
                ((tight * odd + lower.0) % MODULO, (loose + tight * even) % MODULO)
            } else {
                (tight * even % MODULO, loose % MODULO)
            });
        }

        ranks = next;
    }

    println!("{}", ranks.iter().map(|ways| ways.0 + ways.1).sum::<i64>() % MODULO);
}
