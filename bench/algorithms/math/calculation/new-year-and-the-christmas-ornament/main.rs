use shared::read_triple;

fn main() {
    let (yellow, blue, red) = read_triple();
    println!("{}", 3 * blue.min(yellow + 1).min(red - 1));
}
