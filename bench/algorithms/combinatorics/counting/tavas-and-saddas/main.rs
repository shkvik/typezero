use shared::read_text;

fn main() {
    let index =
        read_text().trim().chars().fold(0i64, |index, digit| index * 2 + if digit == '4' { 1 } else { 2 });
    println!("{index}");
}
