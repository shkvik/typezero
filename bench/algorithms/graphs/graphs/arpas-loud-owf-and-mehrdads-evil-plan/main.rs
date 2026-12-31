use shared::{read_int, read_ints};

fn gcd(first: i64, second: i64) -> i64 {
    if second == 0 {
        first
    } else {
        gcd(second, first % second)
    }
}

fn round_from(crushes: &[i64], start: usize) -> Option<i64> {
    let mut person = start;

    for calls in 1..=crushes.len() as i64 {
        person = crushes[person] as usize - 1;

        if person == start {
            return Some(if calls % 2 == 0 { calls / 2 } else { calls });
        }
    }

    None
}

fn main() {
    read_int();
    let crushes = read_ints();
    let rounds = (0..crushes.len()).map(|person| round_from(&crushes, person));
    let time = rounds.reduce(|time, round| Some(time? / gcd(time?, round?) * round?)).flatten();
    println!("{}", time.unwrap_or(-1));
}
