use shared::read_int;

fn main() {
    let mut coin = read_int();
    print!("{coin}");

    while coin > 1 {
        coin /= (2..).find(|factor| coin % factor == 0).unwrap();
        print!(" {coin}");
    }

    println!();
}
