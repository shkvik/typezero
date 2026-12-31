use shared::read_text;

fn common(a: i64, b: i64) -> i64 {
    if b == 0 {
        a
    } else {
        common(b, a % b)
    }
}

fn main() {
    let text = read_text();
    let (start, period) = text[2..].trim_end_matches(')').split_once('(').unwrap();
    let head: i64 = start.parse().unwrap_or(0);
    let nines = 10i64.pow(period.len() as u32) - 1;
    let over = head * nines + period.parse::<i64>().unwrap();
    let under = nines * 10i64.pow(start.len() as u32);
    let divisor = common(over, under);
    println!("{}/{}", over / divisor, under / divisor);
}
