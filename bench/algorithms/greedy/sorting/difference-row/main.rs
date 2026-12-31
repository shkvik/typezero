use shared::{read_int, read_ints};

fn main() {
    read_int();
    let mut numbers = read_ints();
    numbers.sort();
    let last = numbers.len() - 1;
    numbers.swap(0, last);
    let words: Vec<String> = numbers.iter().map(|number| number.to_string()).collect();
    println!("{}", words.join(" "));
}
