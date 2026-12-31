use shared::read_text;

fn main() {
    let letters = read_text().into_bytes();
    let is_palindrome = letters.iter().eq(letters.iter().rev());
    let is_same = letters.iter().all(|letter| *letter == letters[0]);
    println!("{}", if is_same { 0 } else { letters.len() - is_palindrome as usize });
}
