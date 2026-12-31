use shared::read_triple;

fn main() {
    let (a, b, c) = read_triple();
    println!("{}", a * b + b * c + c * a - a - b - c + 1);
}
