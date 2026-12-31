use shared::read_ints;

fn main() {
    let numbers = read_ints();
    let (distance, reach, drive, walk) = (numbers[0], numbers[1], numbers[2], numbers[3]);
    let repair = numbers[4];
    let time = if distance <= reach {
        distance * drive
    } else if repair + reach * drive >= reach * walk {
        reach * drive + (distance - reach) * walk
    } else {
        let parts = distance / reach;
        let rest = distance % reach;
        let whole = parts * reach * drive + (parts - 1) * repair;
        whole + (repair + rest * drive).min(rest * walk)
    };

    println!("{time}");
}
