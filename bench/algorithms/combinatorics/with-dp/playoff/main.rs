use shared::{read_int, read_text};

fn main() {
    let phases = read_int();
    let high = read_text().matches('1').count() as i64;
    let last = (1 << phases) - (1 << (phases - high)) + 1;
    let skills: Vec<String> = (1 << high..=last).map(|skill: i64| skill.to_string()).collect();
    println!("{}", skills.join(" "));
}
