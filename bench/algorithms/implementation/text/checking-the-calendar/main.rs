use shared::read_text;

const DAYS: [&str; 7] = ["monday", "tuesday", "wednesday", "thursday", "friday", "saturday", "sunday"];

fn read_day() -> usize {
    let name = read_text();
    DAYS.iter().position(|day| *day == name).unwrap()
}

fn main() {
    let from = read_day();
    let to = read_day();
    println!("{}", if matches!((to + 7 - from) % 7, 0 | 2 | 3) { "YES" } else { "NO" });
}
