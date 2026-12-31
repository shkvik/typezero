use shared::read_int;

fn main() {
    let size = read_int();
    print!("{size}");

    for number in 1..size {
        print!(" {number}");
    }

    println!();
}
