use shared::{read_pair, Factorials};

fn main() {
    let (pegs, modulo) = read_pair();
    let factorials = Factorials::new(pegs, modulo);
    let half = pegs / 2;
    let mut total = 0;

    for run in half..2 * half {
        let free = (pegs - run - 2).max(0);

        for removed in 0..=free {
            let orders = factorials.choose(free, removed) * factorials.of(run - 1 + removed) % modulo;
            total = (total + orders * (2 * half - run)) % modulo;
        }
    }

    println!("{}", total * pegs % modulo);
}
