use shared::read_int;

fn extend(value: i64, fours: i64, sevens: i64, lucky: &mut Vec<i64>) {
    if fours == sevens {
        lucky.push(value);
    }
    if fours < 5 {
        extend(value * 10 + 4, fours + 1, sevens, lucky);
    }
    if sevens < 5 {
        extend(value * 10 + 7, fours, sevens + 1, lucky);
    }
}

fn main() {
    let least = read_int();
    let mut lucky = Vec::new();
    extend(0, 0, 0, &mut lucky);
    println!("{}", lucky.iter().filter(|value| **value >= least).min().unwrap());
}
