use shared::read_triple;

fn is_lucky(score: i64, place: i64) -> bool {
    let mut value = score / 50 % 475;
    (0..25).any(|_| {
        value = (value * 96 + 42) % 475;
        value + 26 == place
    })
}

fn main() {
    let (place, points, enough) = read_triple();
    let mut score = points % 50;

    while score < enough || !is_lucky(score, place) {
        score += 50;
    }

    println!("{}", ((score - points + 50) / 100).max(0));
}
