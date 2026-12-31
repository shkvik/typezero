use shared::read_pair;

const DAYS: [i64; 12] = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];

fn main() {
    let (month, weekday) = read_pair();
    println!("{}", (DAYS[month as usize - 1] + weekday - 1 + 6) / 7);
}
