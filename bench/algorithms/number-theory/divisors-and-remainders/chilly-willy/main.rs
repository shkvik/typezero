use shared::{power, read_int};

fn main() {
    let length = read_int();

    if length < 3 {
        println!("-1");
    } else if length == 3 {
        println!("210");
    } else {
        let rest = 210 - power(10, length - 1, 210);
        println!("1{}{rest:03}", "0".repeat(length as usize - 4));
    }
}
