use shared::read_text;

fn main() {
    let length = read_text().len();
    println!("{}", 26 * (length + 1) - length);
}
