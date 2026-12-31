use shared::{read_pair, Factorials};

const MODULO: i64 = 1_000_000_007;

fn main() {
    let (length, carries) = read_pair();
    let mut powers = vec![1];

    for index in 0..length as usize {
        powers.push(powers[index] * 3 % MODULO);
    }
    if carries == 0 {
        println!("{}", powers[length as usize]);

        return;
    }

    let power_at = |exponent: i64| if exponent < 0 { 0 } else { powers[exponent as usize] };
    let factorials = Factorials::new(length, MODULO);
    let zeros = length - carries;
    let mut total = 0;

    for groups in 1..=carries {
        let ones = factorials.choose(carries - 1, groups - 1);
        let closed = factorials.choose(zeros, groups) * power_at(length - 2 * groups);
        let open = factorials.choose(zeros, groups - 1) * power_at(length - 2 * groups + 1);
        total = (total + ones * ((closed + open) % MODULO)) % MODULO;
    }

    println!("{total}");
}
