use shared::{read_int, read_text};

fn main() {
    let count = read_int() as usize;
    let text = read_text();
    let mut starts: Vec<usize> = text
        .char_indices()
        .filter(|(place, letter)| text.find(*letter) == Some(*place))
        .map(|(place, _)| place)
        .collect();
    if starts.len() < count {
        println!("NO");

        return;
    }

    starts.truncate(count);
    starts.push(text.len());
    println!("YES");

    for pair in starts.windows(2) {
        println!("{}", &text[pair[0]..pair[1]]);
    }
}
