use shared::read_words;

fn main() {
    let words = read_words();
    let logins = (1..=words[0].len()).map(|size| format!("{}{}", &words[0][..size], &words[1][..1]));
    println!("{}", logins.min().unwrap());
}
