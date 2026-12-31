use shared::read_text;

const DAYS: [i64; 12] = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];

fn read_date() -> Vec<i64> {
    read_text().split('.').map(|part| part.parse().unwrap()).collect()
}

fn is_adult(day: i64, month: i64, year: i64, now: i64) -> bool {
    if !(1..=12).contains(&month) {
        return false;
    }

    let extra = if month == 2 && year % 4 == 0 { 1 } else { 0 };
    day <= DAYS[month as usize - 1] + extra && ((year + 18) * 12 + month) * 31 + day <= now
}

fn main() {
    let finals = read_date();
    let birth = read_date();
    let now = (finals[2] * 12 + finals[1]) * 31 + finals[0];
    let mut is_possible = false;

    for i in 0..3 {
        for j in 0..3 {
            if i != j {
                is_possible |= is_adult(birth[i], birth[j], birth[3 - i - j], now);
            }
        }
    }

    println!("{}", if is_possible { "YES" } else { "NO" });
}
