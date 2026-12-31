use shared::read_text;

fn points(part: &str) -> Option<i64> {
    if part.len() > 7 || (part.len() > 1 && part.starts_with('0')) {
        return None;
    }

    part.parse().ok().filter(|value| *value <= 1_000_000)
}

fn main() {
    let text = read_text();
    let mut most = -1;

    for first in 1..text.len() {
        for second in first + 1..text.len() {
            let rounds = (points(&text[..first]), points(&text[first..second]), points(&text[second..]));

            if let (Some(a), Some(b), Some(c)) = rounds {
                most = most.max(a + b + c);
            }
        }
    }

    println!("{most}");
}
