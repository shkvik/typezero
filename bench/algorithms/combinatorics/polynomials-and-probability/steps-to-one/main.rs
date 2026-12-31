use shared::{power, read_int};

const MODULO: i64 = 1_000_000_007;

fn main() {
    let most = read_int();
    let mut mobius = vec![0; most as usize + 1];
    let mut result = 1;
    mobius[1] = 1;

    for divisor in 1..=most {
        let sign = mobius[divisor as usize];

        for place in (2 * divisor..=most).step_by(divisor as usize) {
            mobius[place as usize] -= sign;
        }
        if divisor > 1 && sign != 0 {
            let count = most / divisor;
            let share = count * power(most - count, MODULO - 2, MODULO) % MODULO;
            result += MODULO - sign * share;
        }
    }

    println!("{}", result % MODULO);
}
