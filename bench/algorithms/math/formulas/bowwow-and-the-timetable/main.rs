use shared::read_text;

fn main() {
    let time = read_text();
    let digits = time.len();

    if time == "0" {
        println!("0");
    } else if time.rfind('1') == Some(0) {
        println!("{}", digits / 2);
    } else {
        println!("{}", (digits + 1) / 2);
    }
}
