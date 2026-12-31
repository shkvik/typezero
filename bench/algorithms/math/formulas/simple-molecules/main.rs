use shared::read_triple;

fn main() {
    let (a, b, c) = read_triple();
    let bonds = [a + b - c, b + c - a, a + c - b];

    if bonds.iter().any(|bond| *bond < 0 || bond % 2 != 0) {
        println!("Impossible");
    } else {
        println!("{} {} {}", bonds[0] / 2, bonds[1] / 2, bonds[2] / 2);
    }
}
