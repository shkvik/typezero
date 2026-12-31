use shared::read_text;

fn main() {
    let word = "CODEFORCES";
    let banner = read_text();
    let is_possible = banner.len() >= word.len()
        && (0..=word.len()).any(|size| banner.starts_with(&word[..size]) && banner.ends_with(&word[size..]));
    println!("{}", if is_possible { "YES" } else { "NO" });
}
