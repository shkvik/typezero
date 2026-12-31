use shared::read_triple;

const MODULO: i64 = 1_000_000_007;

fn main() {
    let (planets, visits, reach) = read_triple();
    let visits = visits as usize;
    let masks = 1usize << reach;
    let mut ways = vec![vec![0; masks]; visits + 1];
    ways[0][0] = 1;

    for _ in 0..planets {
        let mut next = vec![vec![0; masks]; visits + 1];

        for taken in 0..=visits {
            for mask in 0..masks {
                let count = ways[taken][mask];
                let moved = mask << 1 & (masks - 1);
                next[taken][moved] = (next[taken][moved] + count) % MODULO;

                if taken < visits {
                    let goal = &mut next[taken + 1][moved | 1];
                    *goal = (*goal + count * (mask.count_ones() as i64 + 1)) % MODULO;
                }
            }
        }

        ways = next;
    }

    println!("{}", ways[visits].iter().sum::<i64>() % MODULO);
}
