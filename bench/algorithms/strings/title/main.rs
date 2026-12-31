use shared::{read_int, read_text};

fn title(count: u8, text: &str) -> Option<String> {
    let mut letters = text.as_bytes().to_vec();
    let last = letters.len() - 1;

    for place in 0..letters.len() {
        if letters[place] == b'?' {
            letters[place] = letters[last - place];
        }
        if letters[last - place] != b'?' && letters[last - place] != letters[place] {
            return None;
        }
    }

    let mut missing: Vec<u8> = (b'a'..b'a' + count).filter(|letter| !letters.contains(letter)).collect();

    for place in (0..=last / 2).rev() {
        if letters[place] == b'?' {
            let letter = missing.pop().unwrap_or(b'a');
            letters[place] = letter;
            letters[last - place] = letter;
        }
    }
    if missing.is_empty() {
        String::from_utf8(letters).ok()
    } else {
        None
    }
}

fn main() {
    let count = read_int() as u8;
    println!("{}", title(count, &read_text()).unwrap_or(String::from("IMPOSSIBLE")));
}
