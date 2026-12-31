use shared::read_triple;

fn main() {
    let (up, down, unknown) = read_triple();
    let result = if up > down + unknown {
        "+"
    } else if down > up + unknown {
        "-"
    } else if up == down && unknown == 0 {
        "0"
    } else {
        "?"
    };

    println!("{result}");
}
