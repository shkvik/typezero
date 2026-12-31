use shared::read_text;

/// The numbers that fit the text, if the letters X have one digit.
fn count(text: &str, same: char) -> i64 {
    let mut ways = vec![0; 25];
    ways[0] = 1;

    for (index, symbol) in text.chars().enumerate() {
        let mut next = vec![0; 25];

        for digit in '0'..='9' {
            let is_own = symbol == '_' || digit == if symbol == 'X' { same } else { symbol };

            if !is_own || digit == '0' && index == 0 && text.len() > 1 {
                continue;
            }

            for (rest, way) in ways.iter().enumerate() {
                next[(rest * 10 + digit as usize - 48) % 25] += way;
            }
        }

        ways = next;
    }

    ways[0]
}

fn main() {
    let line = read_text();
    let text = line.trim();
    let last = if text.contains('X') { '9' } else { '0' };
    println!("{}", ('0'..=last).map(|same| count(text, same)).sum::<i64>());
}
