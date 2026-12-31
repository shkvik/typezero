use shared::read_int;

fn main() {
    let order = read_int();
    println!("{}", 2 * order * (order - 1) + 1);
}
