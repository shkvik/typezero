use shared::{power, read_triple, Factorials};

const MODULO: i64 = 998_244_353;

fn main() {
    let (count, least, length) = read_triple();
    let factorials = Factorials::new(2 * count + 1, MODULO);
    let mut shares = Vec::new();

    for exponent in 0..=count {
        let whole = factorials.choose(2 * exponent, exponent) * (2 * exponent + 1) % MODULO;
        shares.push(power(whole, MODULO - 2, MODULO) * power(2, exponent, MODULO) % MODULO);
    }

    let mut answer = 0;

    for covering in least..=count {
        let mut own = 0;

        for more in 0..=count - covering {
            let part =
                factorials.choose(count - covering, more) * shares[(covering + more) as usize] % MODULO;
            own += if more % 2 == 0 { part } else { MODULO - part };
        }

        answer = (answer + own % MODULO * factorials.choose(count, covering)) % MODULO;
    }

    println!("{}", answer * (length % MODULO) % MODULO);
}
