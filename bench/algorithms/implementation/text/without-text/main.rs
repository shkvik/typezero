use shared::read_text;

fn main() {
    let answer: i64 = read_text()
        .bytes()
        .map(|letter| match letter {
            b'A'..=b'Z' => (letter - b'A') as i64 + 1,
            b'a'..=b'z' => -((letter - b'a') as i64) - 1,
            _ => 0,
        })
        .sum();
    println!("{answer}");
}
