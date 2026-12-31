use shared::read_int;

fn main() {
    let mut left = read_int();
    let mut bills = 0;

    for bill in [100, 20, 10, 5, 1] {
        bills += left / bill;
        left %= bill;
    }

    println!("{bills}");
}
