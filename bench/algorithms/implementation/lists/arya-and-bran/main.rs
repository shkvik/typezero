use shared::{read_ints, read_pair};

fn main() {
    let (_, wanted) = read_pair();
    let mut stock = 0;
    let mut given = 0;

    for (candies, day) in read_ints().iter().zip(1..) {
        stock += candies;
        let part = stock.min(8);
        stock -= part;
        given += part;

        if given >= wanted {
            println!("{day}");

            return;
        }
    }

    println!("-1");
}
