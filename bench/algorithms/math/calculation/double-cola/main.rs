use shared::read_int;

const QUEUE: [&str; 5] = ["Sheldon", "Leonard", "Penny", "Rajesh", "Howard"];

fn main() {
    let mut left = read_int() - 1;
    let mut copies = 1;

    while left >= copies * 5 {
        left -= copies * 5;
        copies *= 2;
    }

    println!("{}", QUEUE[(left / copies) as usize]);
}
