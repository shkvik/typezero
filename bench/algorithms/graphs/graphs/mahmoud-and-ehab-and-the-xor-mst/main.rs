use shared::read_int;

fn main() {
    let last = read_int() - 1;
    // Each vertex is linked by an edge as heavy as its lowest bit.
    let bits = (0..62).map(|place| 1i64 << place);
    println!("{}", bits.map(|bit| (last / bit - last / bit / 2) * bit).sum::<i64>());
}
