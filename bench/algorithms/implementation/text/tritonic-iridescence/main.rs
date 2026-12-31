use shared::read_text;

fn main() {
    read_text();
    let canvas = format!("?{}?", read_text()).into_bytes();
    let is_wrong = canvas.windows(2).any(|pair| pair[0] != b'?' && pair[0] == pair[1]);
    let is_free = canvas
        .windows(3)
        .any(|part| part[1] == b'?' && (part[0] == part[2] || part[0] == b'?' || part[2] == b'?'));
    println!("{}", if !is_wrong && is_free { "Yes" } else { "No" });
}
