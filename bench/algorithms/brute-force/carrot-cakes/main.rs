use shared::read_ints;

fn main() {
    let numbers = read_ints();
    let (cakes, time, batch, build) = (numbers[0], numbers[1], numbers[2], numbers[3]);
    let batches = (cakes + batch - 1) / batch;
    println!("{}", if (batches - 1) * time > build { "YES" } else { "NO" });
}
