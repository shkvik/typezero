use shared::read_int;

fn main() {
    let blocks = read_int();
    let side = (1..).find(|side| side * side >= blocks).unwrap();
    println!("{}", if side * (side - 1) >= blocks { 4 * side - 2 } else { 4 * side });
}
