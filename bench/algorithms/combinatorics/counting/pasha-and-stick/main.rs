use shared::read_int;

fn main() {
    let length = read_int();
    println!("{}", if length % 2 == 1 { 0 } else { (length / 2 - 1) / 2 });
}
