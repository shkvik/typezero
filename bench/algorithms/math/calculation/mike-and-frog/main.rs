use shared::{read_int, read_pair};

fn reach(from: i64, to: i64, step: (i64, i64), modulo: i64) -> i64 {
    let mut height = from;

    for time in 1..=modulo {
        height = (height * step.0 + step.1) % modulo;

        if height == to {
            return time;
        }
    }

    0
}

fn meet(first: i64, first_cycle: i64, second: i64, second_cycle: i64, modulo: i64) -> Option<i64> {
    if first == 0 || second == 0 {
        return None;
    }

    let rounds = if first_cycle == 0 { 0 } else { 2 * modulo };
    (0..=rounds).map(|round| first + round * first_cycle).find(|time| {
        let later = time - second;
        later == 0 || (later > 0 && second_cycle > 0 && later % second_cycle == 0)
    })
}

fn main() {
    let modulo = read_int();
    let xaniar = read_pair();
    let xaniar_step = read_pair();
    let abol = read_pair();
    let abol_step = read_pair();
    let time = meet(
        reach(xaniar.0, xaniar.1, xaniar_step, modulo),
        reach(xaniar.1, xaniar.1, xaniar_step, modulo),
        reach(abol.0, abol.1, abol_step, modulo),
        reach(abol.1, abol.1, abol_step, modulo),
        modulo,
    );
    println!("{}", time.unwrap_or(-1));
}
