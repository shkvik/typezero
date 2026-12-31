use shared::read_int;

fn main() {
    let count = read_int();

    for bit in (0..=20).rev() {
        if count >> bit & 1 == 1 {
            print!("{} ", bit + 1);
        }
    }

    println!();
}
