use shared::read_int;

fn main() {
    let number = read_int();
    println!("{}", 6 * number * (number - 1) + 1);
}
