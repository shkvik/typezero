use shared::{power, read_pair};

const MODULO: i64 = 1_000_003;

fn main() {
    let (exponent, people) = read_pair();

    if exponent < 62 && people > 1 << exponent {
        println!("1 1");

        return;
    }

    let mut twos = 0;
    let mut rest = (people - 1) / 2;

    while rest > 0 {
        twos += rest;
        rest /= 2;
    }

    let days = power(2, exponent, MODULO);
    let share = power(power(2, MODULO - 2, MODULO), twos, MODULO);
    let under = power(days, people - 1, MODULO) * share % MODULO;
    let mut different = 0;

    if people - 1 < MODULO {
        different = share;

        for index in 1..people {
            different = different * ((days - index + 2 * MODULO) % MODULO) % MODULO;
        }
    }

    println!("{} {under}", (under - different + MODULO) % MODULO);
}
