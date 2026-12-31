use shared::read_triple;

const MODULO: i64 = 1_000_000_007;

fn main() {
    let (factor, from, to) = read_triple();
    let size = to as usize;
    let mut factors = vec![0; size + 1];

    for prime in 2..=size {
        if factors[prime] == 0 {
            for place in (prime..=size).step_by(prime) {
                if factors[place] == 0 {
                    factors[place] = prime;
                }
            }
        }
    }

    let mut best = vec![0, 0];
    let mut total = 0;
    let mut scale = 1;

    for girls in 2..=size {
        let group = factors[girls];
        let compared = (girls * (group - 1) / 2) as i64 % MODULO;
        best.push((compared + best[girls / group]) % MODULO);

        if girls as i64 >= from {
            total = (total + scale * best[girls]) % MODULO;
            scale = scale * factor % MODULO;
        }
    }

    println!("{total}");
}
