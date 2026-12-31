use shared::read_int;

fn main() {
    let size = read_int();
    println!("{}", (size + 1) / 2 * ((size + 2) / 2));
}
