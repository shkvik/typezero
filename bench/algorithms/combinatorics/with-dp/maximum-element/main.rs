use shared::{power, read_pair, Factorials};

const MODULO: i64 = 1_000_000_007;

fn main() {
    let (size, patience) = read_pair();
    let factorials = Factorials::new(size, MODULO);
    // The orders of each length where the search does not stop, over all the orders.
    let mut shares = vec![1];
    let mut window = 1;
    let mut good = 1;

    for length in 1..size {
        let share = window * power(length, MODULO - 2, MODULO) % MODULO;
        shares.push(share);
        good = (good + share) % MODULO;
        window += share;

        if length >= patience {
            window += MODULO - shares[(length - patience) as usize];
        }

        window %= MODULO;
    }

    let right = good * factorials.of(size - 1) % MODULO;
    println!("{}", (factorials.of(size) - right + MODULO) % MODULO);
}
