use shared::read_int;

fn main() {
    println!("{}", ["1 A", "0 A", "1 B", "2 A"][read_int() as usize % 4]);
}
