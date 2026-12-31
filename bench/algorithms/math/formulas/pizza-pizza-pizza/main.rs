use shared::read_int;

fn main() {
    let slices = read_int() + 1;

    if slices == 1 {
        println!("0");
    } else {
        println!("{}", if slices % 2 == 0 { slices / 2 } else { slices });
    }
}
