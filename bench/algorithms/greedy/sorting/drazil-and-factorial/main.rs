use shared::{read_int, read_text};

const PARTS: [&str; 10] = ["", "", "2", "3", "322", "5", "53", "7", "7222", "7332"];

fn main() {
    read_int();
    let mut digits: Vec<char> =
        read_text().bytes().flat_map(|digit| PARTS[(digit - b'0') as usize].chars()).collect();
    digits.sort_by(|one, other| other.cmp(one));
    println!("{}", digits.iter().collect::<String>());
}
