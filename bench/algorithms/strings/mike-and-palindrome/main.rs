use shared::read_text;

fn main() {
    let letters = read_text().into_bytes();
    let size = letters.len();
    let different = (0..size / 2).filter(|index| letters[*index] != letters[size - 1 - index]).count();
    println!("{}", if different == 1 || (different == 0 && size % 2 == 1) { "YES" } else { "NO" });
}
