use shared::read_triple;

fn main() {
    let (duration, loaded, rate) = read_triple();
    let mut ready = loaded;
    let mut starts = 0;

    while ready < duration {
        ready *= rate;
        starts += 1;
    }

    println!("{starts}");
}
