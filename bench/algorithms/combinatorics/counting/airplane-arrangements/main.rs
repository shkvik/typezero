use shared::{power, read_pair};

const MODULO: i64 = 1_000_000_007;

fn main() {
    let (seats, people) = read_pair();
    let circle = seats + 1;
    let share = power(circle, MODULO - 2, MODULO);
    println!("{}", power(2 * circle, people, MODULO) * share % MODULO * (circle - people) % MODULO);
}
