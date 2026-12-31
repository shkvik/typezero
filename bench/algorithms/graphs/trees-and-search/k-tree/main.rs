use shared::read_triple;

const MODULO: i64 = 1_000_000_007;

/// The paths of such a weight where no edge is heavier than the limit.
fn paths(weight: usize, most: usize) -> i64 {
    let mut ways = vec![1];

    for sum in 1..=weight {
        ways.push(ways[sum.saturating_sub(most)..].iter().sum::<i64>() % MODULO);
    }

    ways[weight]
}

fn main() {
    let (weight, children, needed) = read_triple();
    let count = |most: i64| paths(weight as usize, most as usize);
    println!("{}", (count(children) - count(needed - 1) + MODULO) % MODULO);
}
