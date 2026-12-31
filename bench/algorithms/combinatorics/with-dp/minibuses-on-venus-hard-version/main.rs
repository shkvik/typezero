use shared::{power, read_triple};

fn main() {
    let (digits, base, modulo) = read_triple();
    let share = power(base, modulo - 2, modulo);
    let sign = if digits % 2 == 0 { 1 } else { -1 };
    let all = power(base, digits, modulo);
    let turn = (2 - digits % base).rem_euclid(base);
    let mut total = 0;

    if base % 2 == 1 {
        let whole = power(base - 1, digits, modulo);

        for half in 0..base {
            total += whole + sign * if turn * half % base == 0 { base - 1 } else { -1 };
        }
    } else {
        let whole = power(base - 2, digits, modulo);
        let twos = sign * power(2, digits, modulo);
        let middle = base / 2;

        for half in 0..middle {
            let extra = if turn * half % middle == 0 { middle - 1 } else { -1 };
            total = (total + whole + twos * extra + all) % modulo;
        }
    }

    println!("{}", (all - total.rem_euclid(modulo) * share % modulo + modulo) % modulo);
}
