use shared::{read_pair, read_words};

fn main() {
    read_pair();
    let digits = read_words();
    let keys = read_words();
    let pressed: Vec<String> = digits.into_iter().filter(|digit| keys.contains(digit)).collect();
    println!("{}", pressed.join(" "));
}
