use shared::read_int;

fn main() {
    let exponent = read_int();
    println!("{}", if exponent == 0 { 1 } else { [6, 8, 4, 2][exponent as usize % 4] });
}
