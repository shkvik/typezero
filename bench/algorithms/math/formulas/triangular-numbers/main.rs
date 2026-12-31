use shared::read_int;

fn main() {
    let number = read_int();
    let mut sum = 0;
    let mut row = 1;

    while sum < number {
        sum += row;
        row += 1;
    }

    println!("{}", if sum == number { "YES" } else { "NO" });
}
