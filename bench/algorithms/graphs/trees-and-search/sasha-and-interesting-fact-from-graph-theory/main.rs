use shared::{read_pair, Factorials};

const MODULO: i64 = 1_000_000_007;

fn powers_of(base: i64, size: i64) -> Vec<i64> {
    let mut powers = vec![1];

    for index in 0..size as usize {
        powers.push(powers[index] * base % MODULO);
    }

    powers
}

fn main() {
    let (vertices, distance) = read_pair();
    let factorials = Factorials::new(1_000_000, MODULO);
    let weights = powers_of(distance, vertices);
    let forests = powers_of(vertices, vertices);
    let mut total = 0;
    // The path between the two vertices has so many edges, and the others are a forest on its vertices.
    for edges in 1..vertices.min(distance + 1) {
        let rest = (vertices - edges - 1) as usize;
        let path =
            factorials.arrange(vertices - 2, edges - 1) * factorials.choose(distance - 1, edges - 1) % MODULO;
        let trees = if rest == 0 { 1 } else { (edges + 1) * forests[rest - 1] % MODULO };
        total = (total + path * weights[rest] % MODULO * trees) % MODULO;
    }

    println!("{total}");
}
