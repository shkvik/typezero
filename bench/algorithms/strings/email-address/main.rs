use shared::read_text;

fn main() {
    let text = read_text();
    let last = text.len() - 1;
    let middle = text[1..last].replace("dot", ".").replacen("at", "@", 1);
    println!("{}{}{}", &text[..1], middle, &text[last..]);
}
