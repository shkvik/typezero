use shared::read_words;

fn main() {
    let words = read_words();
    let mirrored: String = words[1].chars().rev().collect();
    println!("{}", words[0].parse::<i64>().unwrap() + mirrored.parse::<i64>().unwrap());
}
