use shared::read_int;

const MODULO: i64 = 1_000_000_007;

fn gcd(first: i64, second: i64) -> i64 {
    if second == 0 {
        first
    } else {
        gcd(second, first % second)
    }
}

fn totients(size: usize) -> Vec<i64> {
    let mut values: Vec<i64> = (0..=size as i64).collect();

    for prime in 2..=size {
        if values[prime] == prime as i64 {
            for place in (prime..=size).step_by(prime) {
                values[place] -= values[place] / prime as i64;
            }
        }
    }

    values
}

fn main() {
    let total = read_int();
    let phi = totients(total as usize);
    let mut sum = 0;

    for divisor in 1..total {
        let mut pair = 2 * divisor;

        while pair < total {
            let third = total - pair;
            let least = third / gcd(third, divisor) * divisor;
            sum = (sum + least % MODULO * phi[(pair / divisor) as usize]) % MODULO;
            pair += divisor;
        }
    }

    println!("{sum}");
}
