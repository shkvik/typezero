use shared::read_triple;

fn main() {
    let (length, width, radius) = read_triple();
    println!("{}", if length.min(width) >= 2 * radius { "First" } else { "Second" });
}
