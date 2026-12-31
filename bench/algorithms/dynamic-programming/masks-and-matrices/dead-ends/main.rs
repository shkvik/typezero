use shared::{read_pair, read_triple};

fn main() {
    let (junctions, roads, ends) = read_triple();
    let size = junctions as usize;
    let all = 1 << size;
    let mut links = vec![0; size];
    // The trees by the set of junctions and the set of the dead ends.
    let mut ways = vec![vec![0i64; all]; all];

    for _ in 0..roads {
        let (first, second) = read_pair();
        let (first, second) = (first as usize - 1, second as usize - 1);
        let pair = 1 << first | 1 << second;
        links[first] |= 1 << second;
        links[second] |= 1 << first;
        ways[pair][pair] = 1;
    }

    for mask in 0..all - 1 {
        for leaves in 1..all {
            let count = ways[mask][leaves];

            if count == 0 {
                continue;
            }

            for from in (0..size).filter(|from| mask >> from & 1 == 1) {
                for to in (0..size).filter(|to| mask >> to & 1 == 0 && links[from] >> to & 1 == 1) {
                    let next = leaves & !(1 << from) | 1 << to;
                    // The new dead end has to be the last one, so each tree is built only once.
                    if next >> to == 1 {
                        ways[mask | 1 << to][next] += count;
                    }
                }
            }
        }
    }

    let last = ways[all - 1].iter().enumerate();
    println!(
        "{}",
        last.filter(|(leaves, _)| leaves.count_ones() as i64 == ends).map(|(_, count)| count).sum::<i64>()
    );
}
