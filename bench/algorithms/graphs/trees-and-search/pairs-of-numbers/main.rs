use shared::read_int;

/// The steps back from the pair to (0, 1), if there are such.
fn steps_from(number: i64, other: i64) -> Option<i64> {
    let (mut a, mut b, mut steps) = (number, other, 0);

    while b > 0 {
        steps += a / b;
        (a, b) = (b, a % b);
    }

    (a == 1).then_some(steps - 1)
}

fn main() {
    let number = read_int();
    let best = (1..number).filter_map(|other| steps_from(number, other)).min();
    println!("{}", best.unwrap_or(0));
}
