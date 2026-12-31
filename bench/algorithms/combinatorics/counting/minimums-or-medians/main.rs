use shared::{read_pair, Factorials};

const MODULO: i64 = 998_244_353;

fn with_prefix(factorials: &Factorials, left: i64, actions: i64) -> i64 {
    let mut total = 0;
    let mut upper = if left > 0 { 1 } else { 0 };
    let mut lower = 0;
    let mut bound = -1;

    for mins in 0..=actions {
        let least = (2 * mins - actions).max(0);

        if least >= left {
            break;
        }

        while bound < least - 1 {
            bound += 1;
            lower = (lower + factorials.choose(mins, bound)) % MODULO;
        }

        total = (total + upper - lower + MODULO) % MODULO;
        upper = (2 * upper - factorials.choose(mins, left - 1) + MODULO) % MODULO;
        lower = (2 * lower - factorials.choose(mins, bound) + MODULO) % MODULO;
    }

    total
}

fn without_prefix(factorials: &Factorials, left: i64, actions: i64) -> i64 {
    if actions < left {
        0
    } else {
        factorials.choose((actions - left) / 2 + left, left)
    }
}

fn main() {
    let (half, actions) = read_pair();
    let left = half - actions;
    let factorials = Factorials::new(half + 1, MODULO);
    let total = with_prefix(&factorials, left, actions) + without_prefix(&factorials, left, actions);
    println!("{}", total % MODULO);
}
