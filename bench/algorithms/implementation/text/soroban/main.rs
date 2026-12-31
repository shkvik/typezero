use shared::read_text;

fn main() {
    for letter in read_text().bytes().rev() {
        let digit = (letter - b'0') as usize;
        let five = if digit >= 5 { "-O" } else { "O-" };
        println!("{}|{}-{}", five, "O".repeat(digit % 5), "O".repeat(4 - digit % 5));
    }
}
