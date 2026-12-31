use shared::read_triple;

fn main() {
    let (a, b, both) = read_triple();
    let single = if a == b { 2 * a } else { 2 * a.min(b) + 1 };
    println!("{}", single + 2 * both);
}
