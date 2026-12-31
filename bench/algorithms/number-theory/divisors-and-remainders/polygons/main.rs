use shared::read_pair;

fn main() {
    let (most, polygons) = read_pair();

    if polygons == 1 {
        println!("3");

        return;
    }

    let most = most as usize;
    let mut totient: Vec<usize> = (0..=most).collect();

    for number in 2..=most {
        if totient[number] == number {
            for other in (number..=most).step_by(number) {
                totient[other] -= totient[other] / number;
            }
        }
    }

    totient[3..].sort();
    println!("{}", 2 + totient[3..].iter().take(polygons as usize).sum::<usize>());
}
