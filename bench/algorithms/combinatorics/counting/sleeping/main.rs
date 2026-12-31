use shared::{read_pair, read_triple};

/// How many digits are not noughts.
fn filled(value: i64) -> i64 {
    value.to_string().bytes().filter(|digit| *digit != b'0').count() as i64
}

/// How many times at least so many digits change on the way from nought to a number.
fn changes(last: i64, needed: i64) -> i64 {
    let mut unit = 1;

    for _ in 1..needed {
        unit *= 10;

        if unit > last {
            return 0;
        }
    }

    last / unit
}

fn main() {
    let (hours, minutes, digits) = read_triple();
    let start = read_pair();
    let end = read_pair();
    let turned = filled(minutes - 1);
    let seen = |(hour, minute): (i64, i64)| {
        hour * changes(minutes - 1, digits) + changes(minute, digits) + changes(hour, digits - turned)
    };

    let midnight = (filled(hours - 1) + turned >= digits) as i64;
    let whole = seen((hours - 1, minutes - 1)) + midnight;
    println!("{}", seen(end) - seen(start) + if end < start { whole } else { 0 });
}
