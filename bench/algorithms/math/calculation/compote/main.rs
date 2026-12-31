use shared::read_int;

fn main() {
    let lemons = read_int();
    let apples = read_int() / 2;
    let pears = read_int() / 4;
    println!("{}", 7 * lemons.min(apples).min(pears));
}
