use shared::{power, read_pair, Factorials};

fn main() {
    let (size, modulo) = read_pair();
    let factorials = Factorials::new(size, modulo);
    let mut inverses = vec![1];
    let mut long_powers = vec![1];

    for index in 1..=size {
        let last = index as usize - 1;
        inverses.push(inverses[last] * power(index, modulo - 2, modulo) % modulo);
        long_powers.push(long_powers[last] * (size - 1) % modulo);
    }

    let mut total = 0;

    for paths in 1..size {
        let mut alone = 1;

        for single in 0..paths {
            let long = paths - single;
            let rest = size - single;

            if rest >= 2 * long {
                let orders = inverses[single as usize] * inverses[long as usize] % modulo;
                let cuts = factorials.choose(rest - long - 1, long - 1);
                let goals = alone * long_powers[long as usize] % modulo;
                total = (total + orders * cuts % modulo * goals) % modulo;
            }

            alone = alone * (size - paths) % modulo;
        }
    }

    println!("{}", total * factorials.of(size) % modulo);
}
