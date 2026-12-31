use shared::read_triple;

fn starts(size: i64, jump: i64) -> i64 {
    let last = size - 1;
    (last % jump + 1) * (last / jump + 1)
}

fn main() {
    let (length, width, jump) = read_triple();
    println!("{}", starts(length, jump) * starts(width, jump));
}
