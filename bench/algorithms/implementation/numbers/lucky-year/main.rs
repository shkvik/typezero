use shared::read_int;

fn main() {
    let year = read_int();
    let mut unit = 1;

    while unit * 10 <= year {
        unit *= 10;
    }

    println!("{}", (year / unit + 1) * unit - year);
}
