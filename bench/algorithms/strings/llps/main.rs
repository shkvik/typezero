use shared::read_text;

fn main() {
    let text = read_text();
    let largest = text.chars().max().unwrap();
    println!("{}", text.chars().filter(|letter| *letter == largest).collect::<String>());
}
