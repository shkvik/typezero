use shared::{read_int, read_ints};

fn main() {
    read_int();
    let mut last = 0;

    for minute in read_ints() {
        if minute - last > 15 {
            break;
        }

        last = minute;
    }

    println!("{}", (last + 15).min(90));
}
