use shared::read_text;

fn main() {
    let song = read_text();
    let words: Vec<&str> = song.split("WUB").filter(|word| !word.is_empty()).collect();
    println!("{}", words.join(" "));
}
