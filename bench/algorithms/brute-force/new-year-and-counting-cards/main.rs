use shared::read_text;

fn main() {
    println!("{}", read_text().chars().filter(|side| "aeiou13579".contains(*side)).count());
}
