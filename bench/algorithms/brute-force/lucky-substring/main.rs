use shared::read_text;

fn main() {
    let digits = read_text();
    let fours = digits.matches('4').count();
    let sevens = digits.matches('7').count();
    println!(
        "{}",
        if fours + sevens == 0 {
            -1
        } else if fours >= sevens {
            4
        } else {
            7
        }
    );
}
