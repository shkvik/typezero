use shared::read_int;

fn main() {
    let place = read_int() as usize;
    let digits: String = (1..=3000).map(|number| number.to_string()).collect();
    println!("{}", &digits[place - 1..place]);
}
