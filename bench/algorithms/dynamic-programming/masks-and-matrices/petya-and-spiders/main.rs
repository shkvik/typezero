use shared::read_pair;

fn main() {
    let (first, second) = read_pair();
    let width = first.min(second);
    let masks = 1usize << width;
    // The fewest cells with spiders by the cells of the last two rows.
    let mut costs = vec![vec![1000; masks]; masks];

    for mask in 0..masks {
        costs[0][mask] = mask.count_ones() as i64;
    }

    for _ in 0..first.max(second) {
        let mut next = vec![vec![1000; masks]; masks];

        for above in 0..masks {
            for own in 0..masks {
                let near = above | own | own << 1 | own >> 1;

                for below in (0..masks).filter(|below| (near | below) & (masks - 1) == masks - 1) {
                    let sum = costs[above][own] + below.count_ones() as i64;
                    next[own][below] = next[own][below].min(sum);
                }
            }
        }

        costs = next;
    }

    println!("{}", first * second - costs.iter().map(|row| row[0]).min().unwrap());
}
