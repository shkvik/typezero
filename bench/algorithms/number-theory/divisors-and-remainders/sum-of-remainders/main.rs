use shared::read_pair;

const MODULO: i64 = 1_000_000_007;

fn main() {
    let (number, most) = read_pair();
    let mut sum = (number % MODULO) * (most % MODULO) % MODULO;
    let mut from = 1;

    while from <= number.min(most) {
        let times = number / from;
        let to = most.min(number / times);
        let (count, ends) = (to - from + 1, from + to);
        let (one, other) = if count % 2 == 0 { (count / 2, ends) } else { (count, ends / 2) };
        let line = (one % MODULO) * (other % MODULO) % MODULO;
        sum -= line * (times % MODULO) % MODULO;
        from = to + 1;
    }

    println!("{}", sum.rem_euclid(MODULO));
}
