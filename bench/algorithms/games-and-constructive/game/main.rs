use shared::read_pair;

fn main() {
    let (first, second) = read_pair();
    println!("{}", if first > second { "First" } else { "Second" });
}
