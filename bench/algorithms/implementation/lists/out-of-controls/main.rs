use shared::{read_int, read_ints};

fn main() {
    let size = read_int() as usize;
    let mut lengths: Vec<Vec<i64>> = (0..size).map(|_| read_ints()).collect();

    for middle in 0..size {
        for from in 0..size {
            for to in 0..size {
                lengths[from][to] = lengths[from][to].min(lengths[from][middle] + lengths[middle][to]);
            }
        }
    }

    println!("{}", lengths.iter().flatten().max().unwrap());
}
