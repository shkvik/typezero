use shared::read_text;

fn main() {
    let keys = "qwertyuiopasdfghjkl;zxcvbnm,./";
    let step = if read_text() == "R" { -1 } else { 1 };
    let text: String = read_text()
        .chars()
        .map(|key| {
            let place = keys.find(key).unwrap() as i64 + step;
            keys.as_bytes()[place as usize] as char
        })
        .collect();
    println!("{text}");
}
