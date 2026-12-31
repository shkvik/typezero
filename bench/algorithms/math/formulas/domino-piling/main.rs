use shared::read_pair;

fn main() {
    let (rows, columns) = read_pair();
    println!("{}", rows * columns / 2);
}
