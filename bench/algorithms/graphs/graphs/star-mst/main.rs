use shared::{read_pair, Factorials};

const MODULO: i64 = 998_244_353;

fn main() {
    let (vertices, weights) = read_pair();
    let factorials = Factorials::new(vertices, MODULO);
    let size = vertices as usize;
    // The ways to link so many vertices with the first one by the weights that were seen.
    let mut ways = vec![0; size];
    ways[0] = 1;

    for weight in 1..=weights {
        let mut powers = vec![1];

        for index in 0..size * size {
            powers.push(powers[index] * (weights - weight + 1) % MODULO);
        }

        let mut next = vec![0; size];

        for done in 0..size {
            for added in 0..size - done {
                let edges = done * added + added * added.saturating_sub(1) / 2;
                let own = ways[done] * factorials.choose((done + added) as i64, added as i64) % MODULO;
                next[done + added] = (next[done + added] + own * powers[edges]) % MODULO;
            }
        }

        ways = next;
    }

    println!("{}", ways[size - 1]);
}
