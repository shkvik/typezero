use shared::{read_int, read_ints};

fn main() {
    read_int();
    let mut values = vec![0];
    values.extend(read_ints());
    values.push(1001);
    let mut longest = 0;
    let mut run = 1;

    for pair in values.windows(2) {
        run = if pair[1] == pair[0] + 1 { run + 1 } else { 1 };
        longest = longest.max(run - 2);
    }

    println!("{longest}");
}
