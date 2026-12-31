use shared::read_triple;

fn main() {
    let (left, right, both) = read_triple();
    println!("{}", 2 * (left.min(right) + both).min((left + right + both) / 2));
}
