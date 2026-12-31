use shared::read_pair;

fn totient(value: i64) -> i64 {
    let mut left = value;
    let mut result = value;
    let mut prime = 2;

    while prime * prime <= left {
        if left % prime == 0 {
            result -= result / prime;

            while left % prime == 0 {
                left /= prime;
            }
        }

        prime += 1;
    }
    if left > 1 {
        result - result / left
    } else {
        result
    }
}

fn main() {
    let (value, times) = read_pair();
    let mut result = value;
    let mut left = (times + 1) / 2;

    while left > 0 && result > 1 {
        result = totient(result);
        left -= 1;
    }

    println!("{}", result % 1_000_000_007);
}
