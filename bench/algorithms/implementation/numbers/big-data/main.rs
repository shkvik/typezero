use shared::read_int;

fn main() {
    let place = read_int() as usize;
    println!("{}", &"1001010111001010"[place - 1..place]);
}
