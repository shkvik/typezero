use shared::{power, read_pair};

fn main() {
    let (width, height) = read_pair();
    println!("{}", power(2, width + height, 998_244_353));
}
