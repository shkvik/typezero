use shared::{read_ints, read_pair};

fn main() {
    let minutes = read_ints();
    let wrong = read_ints();
    let (good, bad) = read_pair();
    let mut score = 100 * good - 50 * bad;

    for index in 0..5 {
        let points = 500 * (index as i64 + 1);
        score += (3 * points / 10).max(points - minutes[index] * points / 250 - 50 * wrong[index]);
    }

    println!("{score}");
}
