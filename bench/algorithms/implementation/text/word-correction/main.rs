use shared::read_text;

fn main() {
    read_text();
    let mut result = String::new();
    let mut is_vowel = false;

    for letter in read_text().chars() {
        let own = "aeiouy".contains(letter);

        if !own || !is_vowel {
            result.push(letter);
        }

        is_vowel = own;
    }

    println!("{result}");
}
