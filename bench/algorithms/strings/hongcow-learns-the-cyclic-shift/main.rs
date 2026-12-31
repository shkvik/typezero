use shared::read_text;
use std::collections::HashSet;

fn main() {
    let word = read_text();
    let shifts: HashSet<String> =
        (0..word.len()).map(|shift| format!("{}{}", &word[shift..], &word[..shift])).collect();
    println!("{}", shifts.len());
}
