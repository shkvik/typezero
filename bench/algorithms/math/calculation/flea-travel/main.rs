use shared::read_int;

fn main() {
    let hassocks = read_int();
    println!("{}", if hassocks & (hassocks - 1) == 0 { "YES" } else { "NO" });
}
