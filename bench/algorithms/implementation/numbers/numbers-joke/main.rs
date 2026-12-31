use shared::read_int;

fn digit_sum(value: i64) -> i64 {
    let mut sum = 0;
    let mut rest = value;

    while rest > 0 {
        sum += rest % 10;
        rest /= 10;
    }

    sum
}

fn is_smith(value: i64) -> bool {
    let mut rest = value;
    let mut sum = 0;
    let mut factor = 2;

    while factor * factor <= rest {
        while rest % factor == 0 {
            rest /= factor;
            sum += digit_sum(factor);
        }

        factor += 1;
    }
    if rest == value {
        return false;
    }

    sum + if rest > 1 { digit_sum(rest) } else { 0 } == digit_sum(value)
}

fn main() {
    let wanted = read_int() as usize;
    println!("{}", (2..).filter(|number| is_smith(*number)).nth(wanted - 1).unwrap());
}
