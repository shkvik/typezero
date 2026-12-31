use shared::read_text;

fn main() {
    let size = read_text()
        .chars()
        .fold(0, |size, command| (size * 16 + "><+-.,[]".find(command).unwrap() + 8) % 1_000_003);
    println!("{size}");
}
