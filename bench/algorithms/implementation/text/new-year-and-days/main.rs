use shared::read_words;

fn main() {
    let words = read_words();
    let number: i64 = words[0].parse().unwrap();
    let candies = match (words[2].as_str(), number) {
        ("week", 5 | 6) => 53,
        ("week", _) => 52,
        (_, 31) => 7,
        (_, 30) => 11,
        _ => 12,
    };

    println!("{candies}");
}
