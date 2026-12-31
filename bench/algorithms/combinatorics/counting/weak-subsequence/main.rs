use shared::{power, read_pair, Factorials};

const MODULO: i64 = 1_000_000_007;

/// The strings where so many first letters are different and so many last ones too.
fn strings(factorials: &Factorials, letters: i64, length: i64, distinct: i64) -> i64 {
    if distinct > letters {
        return 0;
    }

    let first = factorials.arrange(letters, distinct);
    let common = 2 * distinct - length;

    if common <= 0 {
        return first * first % MODULO * power(letters, -common, MODULO) % MODULO;
    }

    first * factorials.arrange(letters - common, distinct - common) % MODULO
}

fn main() {
    let (letters, wanted) = read_pair();
    let factorials = Factorials::new(letters, MODULO);
    let mut total = 0;

    for run in 1..=letters {
        let length = wanted + run;
        let own = strings(&factorials, letters, length, run) - strings(&factorials, letters, length, run + 1);
        total = (total + own + MODULO) % MODULO;
    }

    println!("{total}");
}
