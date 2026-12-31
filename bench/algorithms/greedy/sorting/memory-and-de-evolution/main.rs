use shared::read_pair;

fn main() {
    let (large, small) = read_pair();
    let mut sides = [small; 3];
    let mut seconds = 0;

    while sides[0] < large {
        sides = [sides[1], sides[2], large.min(sides[1] + sides[2] - 1)];
        seconds += 1;
    }

    println!("{seconds}");
}
