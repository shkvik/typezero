use shared::{read_int, read_words};

fn main() {
    read_int();
    let volumes = read_words().into_iter().map(|word| word.matches(char::is_uppercase).count());
    println!("{}", volumes.max().unwrap());
}
