use shared::read_int;

fn main() {
    let price = read_int();
    let mut coin = 3;

    while price % coin == 0 {
        coin *= 3;
    }

    println!("{}", price / coin + 1);
}
