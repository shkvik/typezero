use shared::read_pair;

fn digit_sum(value: i64) -> i64 {
    let mut sum = 0;
    let mut rest = value;

    while rest > 0 {
        sum += rest % 10;
        rest /= 10;
    }

    sum
}

fn main() {
    let (most, difference) = read_pair();
    let mut low = 0;
    let mut high = most + 1;

    while high - low > 1 {
        let middle = (low + high) / 2;

        if middle - digit_sum(middle) >= difference {
            high = middle;
        } else {
            low = middle;
        }
    }

    println!("{}", most - high + 1);
}
