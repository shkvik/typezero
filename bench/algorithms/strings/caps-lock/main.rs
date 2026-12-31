use shared::read_text;

fn main() {
    let word = read_text();

    if word[1..].chars().any(|letter| letter.is_lowercase()) {
        println!("{word}");

        return;
    }

    let turned: String =
        word.chars()
            .map(|letter| {
                if letter.is_uppercase() {
                    letter.to_ascii_lowercase()
                } else {
                    letter.to_ascii_uppercase()
                }
            })
            .collect();
    println!("{turned}");
}
