use shared::{read_pair, read_text};

fn main() {
    let (_, wanted) = read_pair();
    let line = read_text();
    let text = line.trim();
    let wanted = wanted as usize;
    let can_be = (0..=text.len() - wanted).any(|start| {
        let (before, rest) = text.split_at(start);
        let (middle, after) = rest.split_at(wanted);
        let longest = |part: &str| part.replace('?', "Y").split('Y').map(|run| run.len()).max().unwrap();
        // The run is exactly as long as wanted: the marks near it have to be ones or unknown.
        let is_closed = !before.ends_with('N') && !after.starts_with('N');
        !middle.contains('Y') && is_closed && longest(before) <= wanted && longest(after) <= wanted
    });

    println!("{}", if can_be { "YES" } else { "NO" });
}
