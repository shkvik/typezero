use shared::read_triple;

fn main() {
    let (players, bottles, towels) = read_triple();
    println!("{} {}", (players - 1) * (2 * bottles + 1), players * towels);
}
