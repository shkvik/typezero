use shared::read_triple;

fn main() {
    let (x, y, steps) = read_triple();
    let spare = steps - x.abs() - y.abs();
    println!("{}", if spare >= 0 && spare % 2 == 0 { "Yes" } else { "No" });
}
