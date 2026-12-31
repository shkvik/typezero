use shared::{read_pair, read_text};

fn main() {
    let (_, travel) = read_pair();
    let (step, back) = read_pair();
    let clock = read_text();
    let start = clock[..2].parse::<i64>().unwrap() * 60 + clock[3..].parse::<i64>().unwrap();
    let met = (300..1440).step_by(step as usize).filter(|time| *time < start + travel && time + back > start);
    println!("{}", met.count());
}
