use shared::read_pair;

fn main() {
    let (x, y) = read_pair();

    if x == y || (x.min(y) == 2 && x.max(y) == 4) {
        println!("=");

        return;
    }

    let first = y as f64 * (x as f64).ln();
    let second = x as f64 * (y as f64).ln();
    println!("{}", if first < second { "<" } else { ">" });
}
