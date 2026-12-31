use shared::read_int;

fn main() {
    let tables = read_int();
    let bugs = tables * (tables + 1) / 2 * (tables + 2) / 3 * (tables + 3) * (tables + 4) / 20;
    let features = tables * (tables + 1) * (tables + 2) / 6;
    println!("{}", bugs * features);
}
