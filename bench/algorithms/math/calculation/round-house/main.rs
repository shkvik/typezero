use shared::read_triple;

fn main() {
    let (entrances, start, walk) = read_triple();
    println!("{}", (start - 1 + walk).rem_euclid(entrances) + 1);
}
