use shared::read_text;

fn main() {
    let letters = read_text() + "b";
    let is_vowel = |letter: u8| b"aouie".contains(&letter);
    let is_fine =
        letters.as_bytes().windows(2).all(|pair| is_vowel(pair[0]) || pair[0] == b'n' || is_vowel(pair[1]));
    println!("{}", if is_fine { "YES" } else { "NO" });
}
