use shared::{power, read_pair, Factorials};

const MODULO: i64 = 998_244_353;

fn main() {
    let (length, colors) = read_pair();

    if length == 1 || colors == 1 {
        println!("1");

        return;
    }

    let factorials = Factorials::new(length, MODULO);
    let mut shares = Vec::new();
    let mut sums: Vec<i64> = Vec::new();
    let mut sum = 0;

    for index in 0..=length {
        let share =
            factorials.arrange(index, index) * power(factorials.of(index), MODULO - 2, MODULO) % MODULO;
        let share = share * power(factorials.of(index), MODULO - 2, MODULO) % MODULO;
        sum = (sum + if index % 2 == 0 { share } else { MODULO - share }) % MODULO;
        shares.push(share);
        sums.push(sum);
    }

    let patterns = |size: i64| {
        let most = size.min(colors);
        let own = |used: i64| power(used, size, MODULO) * shares[used as usize] % MODULO;
        (1..=most).fold(0, |total, used| (total + own(used) * sums[(most - used) as usize]) % MODULO)
    };

    let mut signs = vec![0; length as usize + 1];
    signs[1] = 1;
    let mut answer = 0;

    for factor in 1..length {
        let sign = signs[factor as usize];

        if sign == 0 {
            continue;
        }

        for number in (2 * factor..=length).step_by(factor as usize) {
            signs[number as usize] -= sign;
        }

        answer += sign * (patterns((length + factor - 1) / factor) - 1);
    }

    println!("{}", answer.rem_euclid(MODULO));
}
