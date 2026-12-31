use shared::read_triple;

fn main() {
    let (width, height, rings) = read_triple();
    println!("{}", (0..rings).map(|ring| 2 * (width + height - 8 * ring) - 4).sum::<i64>());
}
