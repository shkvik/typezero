use shared::read_ints;

fn main() {
    let first = read_ints();
    let second = read_ints();
    let is_near = first.iter().zip(&second).any(|(one, other)| one == other);
    println!("{}", if is_near { "YES" } else { "NO" });
}
