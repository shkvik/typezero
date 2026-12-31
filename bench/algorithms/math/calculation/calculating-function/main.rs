use shared::read_int;

fn main() {
    let last = read_int();
    println!("{}", if last % 2 == 0 { last / 2 } else { -(last + 1) / 2 });
}
