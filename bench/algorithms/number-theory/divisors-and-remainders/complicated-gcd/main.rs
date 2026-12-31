use shared::read_words;

fn main() {
    let words = read_words();
    println!("{}", if words[0] == words[1] { &words[0] } else { "1" });
}
