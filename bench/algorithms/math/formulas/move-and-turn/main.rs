use shared::read_int;

fn main() {
    let steps = read_int();
    let half = steps / 2 + 1;
    println!("{}", if steps % 2 == 0 { half * half } else { 2 * half * (half + 1) });
}
