use shared::read_triple;

fn is_prime(value: i64) -> bool {
    let mut divisor = 2;

    while divisor * divisor <= value {
        if value % divisor == 0 {
            return false;
        }

        divisor += 1;
    }

    value > 1
}

fn count_up_to(limit: i64, factor: i64) -> i64 {
    if factor > limit || !is_prime(factor) {
        return 0;
    }

    let rest = limit / factor;
    rest - (2..factor.min(rest + 1)).map(|smaller| count_up_to(rest, smaller)).sum::<i64>()
}

fn main() {
    let (from, to, factor) = read_triple();
    println!("{}", count_up_to(to, factor) - count_up_to(from - 1, factor));
}
