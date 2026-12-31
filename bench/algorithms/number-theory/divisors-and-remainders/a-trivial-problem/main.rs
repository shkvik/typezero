use shared::read_int;

fn main() {
    let wanted = read_int();
    let mut zeros = 0;
    let mut number = 0;

    while zeros < wanted {
        number += 5;
        let mut left = number;

        while left % 5 == 0 {
            left /= 5;
            zeros += 1;
        }
    }
    if zeros == wanted {
        let numbers: Vec<String> = (number..number + 5).map(|value| value.to_string()).collect();
        println!("5\n{}", numbers.join(" "));
    } else {
        println!("0");
    }
}
