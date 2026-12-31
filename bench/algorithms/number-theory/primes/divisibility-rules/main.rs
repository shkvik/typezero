use shared::read_pair;

/// How many last digits tell if a number is divisible; none if any count is not enough.
fn digits_for(base: i64, part: i64) -> Option<i64> {
    let mut rest = 1;
    (1..=10).find(|_| {
        rest = rest * base % part;
        rest == 0
    })
}

fn type_of(base: i64, part: i64) -> &'static str {
    if digits_for(base, part).is_some() {
        "2-type"
    } else if (base - 1) % part == 0 {
        "3-type"
    } else if (base + 1) % part == 0 {
        "11-type"
    } else {
        "7-type"
    }
}

fn is_mixed(base: i64, divisor: i64) -> bool {
    let mut rest = divisor;

    for factor in 2..=divisor {
        let mut part = 1;

        while rest % factor == 0 {
            rest /= factor;
            part *= factor;
        }
        if part > 1 && type_of(base, part) == "7-type" {
            return false;
        }
    }

    true
}

fn main() {
    let (base, divisor) = read_pair();

    match type_of(base, divisor) {
        "7-type" if is_mixed(base, divisor) => println!("6-type"),
        "2-type" => println!("2-type\n{}", digits_for(base, divisor).unwrap()),
        kind => println!("{kind}"),
    }
}
