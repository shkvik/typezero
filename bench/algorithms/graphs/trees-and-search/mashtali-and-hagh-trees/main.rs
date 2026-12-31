use shared::{power, read_int};

const MODULO: i64 = 998_244_353;

/// The ways to choose two of the trees, maybe the same.
fn pairs(count: i64) -> i64 {
    count * (count + 1) % MODULO * ((MODULO + 1) / 2) % MODULO
}

fn triples(count: i64) -> i64 {
    count * (count + 1) % MODULO * (count + 2) % MODULO * power(6, MODULO - 2, MODULO) % MODULO
}

fn main() {
    let depth = read_int() as usize;
    // The trees of each depth where a vertex has at most two children, and their sums.
    let mut trees = vec![1];
    let mut sums = vec![0, 1];

    for level in 1..=depth {
        let (last, small) = (trees[level - 1], sums[level - 1]);
        let own = (last + last * small + pairs(last)) % MODULO;
        trees.push(own);
        sums.push((sums[level] + own) % MODULO);
    }

    let (last, small) = (trees[depth - 1], sums[depth - 1]);
    let three = (triples(last) + pairs(last) * small + last * pairs(small)) % MODULO;
    let mut answer = 2 * (trees[depth] + three) - 1;

    for level in 1..depth {
        let split = (trees[level] - trees[level - 1] + MODULO) % MODULO;
        let other = (trees[depth - 1 - level] - 1 + MODULO) % MODULO;
        answer = (answer + split * other) % MODULO;
    }

    println!("{}", answer % MODULO);
}
