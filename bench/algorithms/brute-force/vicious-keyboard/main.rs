use shared::read_text;

fn main() {
    let letters = read_text();
    let mut best = letters.matches("VK").count();

    for index in 0..letters.len() {
        let changed = if &letters[index..=index] == "V" { "K" } else { "V" };
        let text = format!("{}{}{}", &letters[..index], changed, &letters[index + 1..]);
        best = best.max(text.matches("VK").count());
    }

    println!("{best}");
}
