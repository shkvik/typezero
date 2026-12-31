use shared::read_text;

/// Days since the start of year 0; a year begins in March, so that February is its last month.
fn read_day() -> i64 {
    let parts: Vec<i64> = read_text().split(':').map(|part| part.parse().unwrap()).collect();
    let (month, day) = ((parts[1] + 9) % 12, parts[2]);
    let year = parts[0] - month / 10;
    year * 365 + year / 4 - year / 100 + year / 400 + (month * 306 + 5) / 10 + day - 1
}

fn main() {
    println!("{}", (read_day() - read_day()).abs());
}
