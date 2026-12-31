use shared::read_int;

fn main() {
    let books = read_int();
    let mut digits = 0;
    let mut start = 1;

    while start <= books {
        digits += books - start + 1;
        start *= 10;
    }

    println!("{digits}");
}
