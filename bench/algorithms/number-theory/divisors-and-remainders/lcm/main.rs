use shared::read_int;

fn main() {
    let value = read_int();
    let mut count = 0;
    let mut divisor = 1;

    while divisor * divisor <= value {
        if value % divisor == 0 {
            count += if divisor * divisor == value { 1 } else { 2 };
        }

        divisor += 1;
    }

    println!("{count}");
}
