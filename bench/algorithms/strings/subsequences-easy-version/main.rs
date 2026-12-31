use shared::{read_pair, read_text};
use std::collections::HashSet;

fn main() {
    let (length, wanted) = read_pair();
    let text = read_text();
    let mut seen = HashSet::from([text.clone()]);
    let mut queue = vec![text];
    let mut cost = 0;
    let mut head = 0;

    while head < queue.len() && head < wanted as usize {
        let text = queue[head].clone();
        cost += length - text.len() as i64;

        for place in 0..text.len() {
            let shorter = format!("{}{}", &text[..place], &text[place + 1..]);

            if seen.insert(shorter.clone()) {
                queue.push(shorter);
            }
        }

        head += 1;
    }

    println!("{}", if queue.len() as i64 >= wanted { cost } else { -1 });
}
