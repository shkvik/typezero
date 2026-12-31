use shared::read_pair;

fn is_lucky(value: i64) -> bool {
    value.to_string().bytes().all(|digit| digit == b'4' || digit == b'7')
}

/// The lucky numbers up to a limit that begin with a value.
fn count_lucky(value: i64, limit: i64) -> i64 {
    if value > limit {
        return 0;
    }

    (value > 0) as i64 + count_lucky(value * 10 + 4, limit) + count_lucky(value * 10 + 7, limit)
}

fn main() {
    let (size, order) = read_pair();
    let tail = size.min(13);
    let start = size - tail;
    let mut left: Vec<i64> = (start + 1..=size).collect();
    let mut ways: i64 = (1..=tail).product();

    if order > ways {
        println!("-1");

        return;
    }

    let mut result = count_lucky(0, start);
    let mut rest = order - 1;

    for place in start + 1..=size {
        ways /= left.len() as i64;
        let number = left.remove((rest / ways) as usize);
        rest %= ways;

        if is_lucky(place) && is_lucky(number) {
            result += 1;
        }
    }

    println!("{result}");
}
