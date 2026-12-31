use shared::read_text;

fn main() {
    let first = read_text().to_lowercase();
    let second = read_text().to_lowercase();
    println!("{}", first.cmp(&second) as i64);
}
