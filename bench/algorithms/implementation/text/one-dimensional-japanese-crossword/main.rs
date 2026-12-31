use shared::{read_int, read_text};

fn main() {
    read_int();
    let groups: Vec<String> = read_text()
        .split('W')
        .filter(|group| !group.is_empty())
        .map(|group| group.len().to_string())
        .collect();
    println!("{}\n{}", groups.len(), groups.join(" "));
}
