use shared::read_int;

fn main() {
    let state = read_int();
    println!("{}", state.max(state / 10).max(state / 100 * 10 + state % 10));
}
