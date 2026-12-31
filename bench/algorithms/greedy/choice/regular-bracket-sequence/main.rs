use shared::read_int;

fn main() {
    let opened = read_int();
    read_int();
    let mixed = read_int();
    let closed = read_int();
    println!("{}", (opened == closed && (mixed == 0 || opened > 0)) as i64);
}
