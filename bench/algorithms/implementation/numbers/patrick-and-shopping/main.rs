use shared::read_triple;

fn main() {
    let (first, second, between) = read_triple();
    let ways =
        [first + second + between, 2 * (first + second), 2 * (first + between), 2 * (second + between)];
    println!("{}", ways.iter().min().unwrap());
}
