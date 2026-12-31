use shared::read_int;

fn main() {
    let size = read_int();

    if size % 2 == 1 {
        println!("-1");

        return;
    }

    for pair in 1..=size / 2 {
        print!("{} {} ", 2 * pair, 2 * pair - 1);
    }

    println!();
}
