use shared::read_text;

fn main() {
    let text = read_text().to_lowercase();
    let mut result = String::new();
    let mut is_start = true;
    let mut needs_space = false;

    for symbol in text.chars() {
        if !symbol.is_ascii_lowercase() {
            needs_space = true;

            if symbol != ' ' {
                result.push(symbol);
                is_start = symbol == '.';
            }

            continue;
        }
        if needs_space && !result.is_empty() {
            result.push(' ');
        }

        result.push(if is_start { symbol.to_ascii_uppercase() } else { symbol });
        is_start = false;
        needs_space = false;
    }

    println!("{result}");
}
