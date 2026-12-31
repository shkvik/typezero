use shared::{read_int, read_ints};

fn main() {
    let mut left = read_int();

    for (pages, day) in read_ints().iter().zip(1..).cycle() {
        left -= pages;

        if left <= 0 {
            println!("{day}");

            return;
        }
    }
}
